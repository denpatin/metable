module Store
  class Base
    def create(table, attrs)
      writing(:create, table, attrs) do
        typed, errors = RecordValidator.new(table, attrs, store: self).call
        next Result.new(row: nil, errors: errors) if errors.any?

        row = insert(table, typed)
        log("create", row, diff(nil, row))
        Result.new(row: row, errors: {})
      end
    end

    def update(table, key, attrs) = change(table, key, attrs, "update")

    def revert(table, key, attrs) = change(table, key, attrs, "restore")

    def change(table, key, attrs, action)
      writing(:change, table, key, attrs, action) do
        row = find(table, key)
        next Result.failure(:not_found) if row.nil?

        names = attrs.to_h.keys.map(&:to_s)
        typed, errors = RecordValidator.new(table, attrs, store: self, only: names).call
        next Result.new(row: row, errors: errors) if errors.any?

        updated = write(table, key, typed)
        changes = diff(row, updated)
        log(action, updated, changes) if changes.any?
        Result.new(row: updated, errors: {})
      end
    end

    def restore(table, key, attrs)
      writing(:restore, table, key, attrs) do
        next Result.failure(:exists, key: key) if find(table, key)

        typed, errors = RecordValidator.new(table, attrs, store: self).call
        next Result.new(row: nil, errors: errors) if errors.any?

        row = insert(table, typed, key: key)
        log("restore", row, diff(nil, row))
        Result.new(row: row, errors: {})
      end
    end

    def destroy(table, key)
      writing(:destroy, table, key) do
        row = find(table, key)
        next false if row.nil?

        remove(table, key)
        invalidate(table)
        log("destroy", row, diff(row, nil))
        true
      end
    end

    def find_within(table, key, filters)
      list(table, per: 1, filters: [*filters, {"op" => "key", "value" => key}]).rows.first
    end

    def each_row(table, labels: false, &)
      each_batch(table) { |rows| (labels ? warm_rows(rows) : rows).each(&) }
    end

    def list(table, page: 1, per: 20, filters: [], sort: nil, search: nil)
      scope = scoped(table, filters, search)
      page = [page.to_i, 1].max
      rows = read(table, sorted(table, scope, sort).offset((page - 1) * per).limit(per))
      Page.new(rows: warm_rows(rows), total: scope.count, page: page, per: per)
    end

    def count(table, filters: []) = scoped(table, filters).count

    def aggregate(table, op, field, filters: [])
      scope = scoped(table, filters)
      op == "count" || field.nil? ? scope.count : measure(scope, op, field)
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
      cells = tallies(scoped(table, filters), [row_field, col_field].compact, field, bucket)
      Crosstab.new(self, row_field, col_field, op: op, bucket: bucket, limit: limit).call(cells)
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
      return rows if rows.empty?

      rows.first.table.reference_fields.group_by(&:target_table).each do |target, fields|
        warm_labels(target, rows.flat_map { |row| fields.map { |field| row.values[field.name] } })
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

    def writing(action, *)
      return action == :destroy ? false : Result.failure(:busy) if Switch.active.exists?

      DataMode.hold do |mode|
        next yield if mode == self.class::MODE

        Store.current.public_send(action, *)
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
      Array(filters).filter_map do |filter|
        op = filter["op"].to_s
        case op
        when "key"
          [nil, "keys", filter["value"]]
        when "mine"
          [nil, "keys", Activity.created_keys(table, filter["value"])]
        when *OPERATORS
          resolve_condition(filter_field(table, filter["field_id"].to_s), op, filter["value"])
        end
      end
    end

    def filter_field(table, id) = id == ADDED.id ? ADDED : stored_field(table, id)

    def stored_field(table, id) = table.fields.find { |field| field.stored? && field.id == id.to_i }

    def resolve_condition(field, op, value)
      return nil if field.nil?

      case op
      when "within"
        value = Period.parse(value)
      when "eq", "ne", "gt", "lt"
        value = FieldType.cast(field.field_type, value)
      else
        return [field, op, value]
      end

      [field, op, value] unless value.nil?
    rescue FieldType::CastError
      nil
    end

    def bounds(field, period) = field.date? ? period.dates : period.times

    def textual_fields(table) = table.fields.select(&:textual?)
  end
end
