module Store
  class Base
    def create(table, attrs)
      typed, errors = RecordValidator.new(table, attrs, store: self).call
      return Result.new(row: nil, errors: errors) if errors.any?
      row = insert(table, typed)
      log("create", row, diff(nil, row))
      Result.new(row: row, errors: {})
    end

    def update(table, key, attrs) = change(table, key, attrs, "update")

    def revert(table, key, attrs) = change(table, key, attrs, "restore")

    def change(table, key, attrs, action)
      row = find(table, key)
      return Result.failure(:not_found) if row.nil?
      names = attrs.to_h.keys.map(&:to_s)
      typed, errors = RecordValidator.new(table, attrs, store: self, only: names).call
      return Result.new(row: row, errors: errors) if errors.any?
      updated = write(table, key, typed)
      changes = diff(row, updated)
      log(action, updated, changes) if changes.any?
      Result.new(row: updated, errors: {})
    end

    def restore(table, key, attrs)
      return Result.failure(:exists, key: key) if find(table, key)
      typed, errors = RecordValidator.new(table, attrs, store: self).call
      return Result.new(row: nil, errors: errors) if errors.any?
      row = insert(table, typed, key: key)
      log("restore", row, diff(nil, row))
      Result.new(row: row, errors: {})
    end

    def destroy(table, key)
      row = find(table, key)
      return false if row.nil?
      remove(table, key)
      invalidate(table)
      log("destroy", row, diff(row, nil))
      true
    end

    def each_row(table, &block)
      each_batch(table) { |rows| warm_rows(rows).each(&block) }
    end

    def series(table, group_field, op, field, filters: [], bucket: "month", limit: 12)
      summary = summarize(table, group_field, nil, op, field, filters: filters, bucket: bucket, limit: limit)
      summary.rows.filter_map do |row|
        value = summary.cells[[row.key, nil]]
        [row.label, value] unless value.nil?
      end
    end

    def summarize(table, row_field, col_field, op, field, filters: [], bucket: "month", limit: 12)
      op = "count" if field.nil?
      field = nil if op == "count"
      fields = [row_field, col_field, field].compact.uniq
      lists = Hash.new { |hash, key| hash[key] = Hash.new { |inner, inner_key| inner[inner_key] = [] } }
      tuples(table, fields, filters).each do |values|
        by = fields.zip(values).to_h
        row = group_key(row_field, by[row_field], bucket)
        next if row_field.dated? && row.nil?
        col = col_field && group_key(col_field, by[col_field], bucket)
        next if col_field&.dated? && col.nil?
        lists[row][col] << (field ? by[field] : 1)
      end

      rows = keep(row_field, lists.keys, op, limit) { |key| lists[key].values.flatten }
      cols = if col_field
        keep(col_field, lists.values.flat_map(&:keys).uniq, op, limit) { |key|
          lists.values.flat_map { |by_col| by_col.fetch(key, []) }
        }
      else
        [nil]
      end

      merged = Hash.new { |hash, key| hash[key] = Hash.new { |inner, inner_key| inner[inner_key] = [] } }
      lists.each do |row, by_col|
        by_col.each do |col, list|
          merged[rows.include?(row) ? row : OTHER][cols.include?(col) ? col : OTHER].concat(list)
        end
      end

      rows += [OTHER] if merged.key?(OTHER)
      cols += [OTHER] if merged.values.any? { |by_col| by_col.key?(OTHER) }
      cells = rows.product(cols).to_h { |row, col|
        [[row, col], merged.key?(row) && merged[row].key?(col) ? reduce(op, merged[row][col]) : nil]
      }
      warm_labels(row_field.target_table, rows) if row_field.reference?
      warm_labels(col_field.target_table, cols) if col_field&.reference?
      Summary.new(
        rows: rows.map { |key| Group.new(key: key, label: group_label(row_field, key, row_field.dated? && bucket)) },
        cols: cols.map { |key|
          Group.new(key: key, label: col_field && group_label(col_field, key, col_field.dated? && bucket))
        },
        cells: cells,
        row_totals: rows.to_h { |row| [row, reduce(op, merged[row].values.flatten)] },
        col_totals: cols.to_h { |col| [col, reduce(op, merged.values.flat_map { |by_col| by_col.fetch(col, []) })] },
        total: reduce(op, merged.values.flat_map { |by_col| by_col.values.flatten })
      )
    end

    def label_for(row)
      field = row.table.fields.find { |f| f.field_type == "text" && row.values[f.name].present? }
      field ||= row.table.fields.find { |f| !f.reference? && !row.values[f.name].nil? }
      field ? FieldType.display(field.field_type, row.values[field.name]) : "#{row.table.label} ##{row.key}"
    end

    def labels_for(table)
      unless complete_labels.include?(table.id)
        labels[table.id] = label_rows(table).to_h { |row| [row.key, label_for(row)] }
        complete_labels << table.id
      end

      labels[table.id]
    end

    def label_for_key(table, key)
      return nil if key.nil?
      warm_labels(table, [key])
      labels[table.id][key] || "##{key}"
    end

    def warm_labels(table, keys)
      known = labels[table.id]
      missing = keys.compact.uniq.reject { |key| key == OTHER || known.key?(key) }
      return if missing.empty? || complete_labels.include?(table.id)
      rows_for_keys(table, missing).each { |row| known[row.key] = label_for(row) }
      missing.each { |key| known[key] = nil unless known.key?(key) }
    end

    def warm_rows(rows)
      rows.group_by(&:table).each do |table, list|
        table.reference_fields.each do |field|
          warm_labels(field.target_table, list.map { |row| row.values[field.name] })
        end
      end

      rows
    end

    def invalidate(table)
      labels.delete(table.id)
      complete_labels.delete(table.id)
    end

    private

    def labels = @labels ||= Hash.new { |hash, id| hash[id] = {} }

    def label_rows(table)
      text = table.fields.select { |f| f.field_type == "text" }
      return all(table) if text.empty?
      rows = text_rows(table, text)
      missing = rows.filter_map { |row| row.key if text.none? { |f| row.values[f.name].present? } }
      return rows if missing.empty?
      refetch = missing.to_set
      rows.reject { |row| refetch.include?(row.key) } + rows_for_keys(table, missing)
    end

    def complete_labels = @complete_labels ||= Set.new

    def keep(field, keys, op, limit)
      return keys.compact.sort.last(limit) if field.dated?
      keys.sort_by { |key| [-(reduce(op, yield(key)) || 0).to_f, key.to_s] }.first(limit)
    end

    def group_key(field, value, bucket)
      field.dated? ? bucket_start(value, bucket) : value
    end

    def bucket_start(value, bucket)
      return nil unless value.respond_to?(:to_date)
      date = value.to_date
      case bucket
      when "day"
        date
      when "year"
        date.beginning_of_year
      else
        date.beginning_of_month
      end
    end

    def reduce(op, numbers)
      return numbers.size if op == "count"
      numbers = numbers.select { |v| v.is_a?(Numeric) }
      case op
      when "sum"
        numbers.sum
      when "avg"
        numbers.empty? ? nil : numbers.sum.to_d / numbers.size
      when "min"
        numbers.min
      when "max"
        numbers.max
      end
    end

    def group_label(field, key, bucket)
      return I18n.t("widgets.other") if key == OTHER
      return I18n.t("widgets.empty_group") if key.nil?
      return bucket_label(key, bucket) if bucket
      return label_for_key(field.target_table, key) if field.reference?
      FieldType.display(field.field_type, key)
    end

    def bucket_label(date, bucket)
      case bucket
      when "day"
        I18n.l(date, format: :short)
      when "year"
        date.year.to_s
      else
        I18n.l(date, format: :month)
      end
    end

    def diff(before, after)
      (before || after).table.fields.select(&:stored?).each_with_object({}) do |field, out|
        old_value = before && before.values[field.name]
        new_value = after && after.values[field.name]
        next if old_value == new_value
        out[field.name] = [
          FieldType.serialize(field.field_type, old_value),
          FieldType.serialize(field.field_type, new_value)
        ]
      end
    end

    def log(action, row, changes)
      Activity.log!(action, "record", label: row.table.label, table: row.table, key: row.key, diff: changes)
    end

    def finalize(row)
      row.table.fields.each { |field| row.values[field.name] = field.compute(row.values) if field.computed? }
      row
    end

    def resolve_filters(table, filters)
      fields = table.fields.select(&:stored?).index_by(&:id)
      Array(filters).filter_map do |filter|
        op = filter["op"].to_s
        if op == "mine"
          next [nil, op, filter["value"].blank? ? Activity.none : Activity.created_keys(table, filter["value"])]
        end

        field = filter["field_id"].to_s == ADDED.id ? ADDED : fields[filter["field_id"].to_i]
        next if field.nil? || !OPERATORS.include?(op)
        value = filter["value"]
        if op == "within"
          value = Period.parse(value)
          next if value.nil?
        elsif %w[eq ne gt lt].include?(op)
          begin
            value = FieldType.cast(field.field_type, value)
          rescue FieldType::CastError
            next
          end

          next if value.nil?
        end

        [field, op, value]
      end
    end

    def textual_fields(table) = table.fields.select { |f| FieldType::TEXTUAL.include?(f.field_type) }

    def blank_value?(value) = value.nil? || value == ""

    def compare(a, b)
      return 0 if a.nil? && b.nil?
      return 1 if a.nil?
      return -1 if b.nil?
      (a <=> b) || (a.to_s <=> b.to_s)
    end
  end
end
