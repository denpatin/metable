module Store
  class Eav < Base
    MODE = DataMode::METABLE

    def all(table)
      @rows ||= {}
      @rows[table.id] ||= read(table, records(table).order(key: :desc))
    end

    def each_batch(table, of: 500)
      records(table).in_batches(of: of) { |relation| yield read(table, relation.order(:id)) }
    end

    def counts(tables)
      found = MetaRecord.where(meta_table_id: tables.map(&:id)).group(:meta_table_id).count
      tables.to_h { |table| [table.id, found.fetch(table.id, 0)] }
    end

    def find(table, key) = read(table, records(table).where(key: key)).first

    def invalidate(table)
      @rows&.delete(table.id)
      super
    end

    private

    def records(table) = MetaRecord.where(meta_table_id: table.id)

    def read(table, scope, fields = nil)
      records = scope.pluck(:id, :key, :created_at, :updated_at)
      return [] if records.empty?

      raw = raw_values(scope, (fields || table.fields).select(&:stored?))
      records.map do |id, key, created_at, updated_at|
        values = (fields || table.fields).to_h { |field| [field.name, read_value(field, raw[id][field.id])] }
        row = Row.new(table: table, key: key, values: values, created_at: created_at, updated_at: updated_at)
        fields ? row : finalize(row)
      end
    end

    def raw_values(scope, fields)
      raw = Hash.new { |hash, id| hash[id] = {} }
      MetaValue
        .where(meta_record_id: scope.select(:id), meta_field_id: fields.map(&:id))
        .pluck(:meta_record_id, :meta_field_id, :value)
        .each { |record_id, field_id, value| raw[record_id][field_id] = value }
      raw
    end

    def read_value(field, raw)
      FieldType.cast(field.field_type, raw)
    rescue FieldType::CastError
      raw
    end

    def rows_for_keys(table, keys) = read(table, records(table).where(key: keys))

    def text_rows(table, fields) = read(table, records(table), fields)

    def measure(scope, op, field)
      number = MetaValue.arel_table[:number]
      size, sum, min, max = MetaValue
        .where(meta_field_id: field.id, meta_record_id: scope.select(:id))
        .pick(number.count, number.sum, number.minimum, number.maximum)
      tally(field, size, size, sum, min, max).value(op)
    end

    def tally(field, rows, size = 0, *numbers)
      sum, min, max = field&.whole? ? numbers.map { |number| number&.to_i } : numbers
      Tally.new(rows: rows, size: size, sum: sum, min: min, max: max)
    end

    def tallies(scope, groups, field, bucket)
      selects = groups.each_with_index.map do |group, i|
        scope = scope.joins(value_join("group#{i}", group)) unless group.is_a?(Added)
        group_sql(group, "group#{i}.value", bucket)
      end

      measures = ["count(*)"]
      if field
        scope = scope.joins(value_join("measured", field))
        measures += %w[count sum min max].map { |op| "#{op}(measured.number)" }
      end

      collect(
        scope.group(*selects.map { Arel.sql(it) }).pluck(*(selects + measures).map { Arel.sql(it) }),
        groups,
        field
      )
    end

    def collect(rows, groups, field)
      cells = Hash.new { |hash, key| hash[key] = Tally.new }
      rows.each do |values|
        keys = groups.map { |group| group.dated? ? values.shift : read_value(group, values.shift) }
        next if groups.zip(keys).any? { |group, key| group.dated? && key.nil? }

        cells[[keys.first, keys[1]]].merge(tally(field, *values))
      end

      cells
    end

    def group_sql(group, column, bucket)
      moment = if group.is_a?(Added)
        "meta_records.created_at AT TIME ZONE 'UTC'"
      elsif group.date?
        "CASE WHEN pg_input_is_valid(#{column}, 'date') THEN #{column}::date::timestamp END"
      elsif group.datetime?
        "CASE WHEN pg_input_is_valid(#{column}, 'timestamptz') THEN #{column}::timestamptz END"
      else
        return column
      end

      moment = MetaRecord.sanitize_sql_array(["(#{moment}) AT TIME ZONE ?", Time.zone.tzinfo.name]) unless group.date?
      MetaRecord.sanitize_sql_array(["date_trunc(?, #{moment})::date", bucket])
    end

    def value_join(name, field)
      "LEFT JOIN meta_values #{name} ON #{name}.meta_record_id = meta_records.id " \
        "AND #{name}.meta_field_id = #{field.id.to_i}"
    end

    def scoped(table, filters, search = nil)
      scope = resolve_filters(table, filters).reduce(records(table)) do |relation, (field, op, value)|
        next relation.where(key: value) if op == "keys"
        next filtered_by_added(relation, op, value) if field.is_a?(Added)

        filtered(relation, field, op, value)
      end

      search.present? ? searched(table, scope, search) : scope
    end

    def filtered(scope, field, op, value)
      values = values_of(field)
      return scope.where.not(values.arel.exists) if op == "empty"
      return scope.where.not(values.where(stored(field, value)).arel.exists) if op == "ne"

      scope.where(matching(values, field, op, value).arel.exists)
    end

    def matching(values, field, op, value)
      case op
      when "eq"
        values.where(stored(field, value))
      when "within"
        range = bounds(field, value)
        values.where(value: serialize(field, range.begin)..serialize(field, range.end))
      when "gt", "lt"
        column, bound = stored(field, value).first
        values.where(MetaValue.arel_table[column].public_send(op, bound))
      when "contains"
        values.where(like(value))
      else
        values
      end
    end

    def filtered_by_added(scope, op, value)
      case op
      when "within"
        scope.where(created_at: value.times)
      when "eq"
        scope.where(created_at: value)
      when "ne"
        scope.where.not(created_at: value)
      when "gt", "lt"
        scope.where(MetaRecord.arel_table[:created_at].public_send(op, value))
      when "empty"
        scope.none
      else
        scope
      end
    end

    def searched(table, scope, search)
      fields = textual_fields(table)
      return scope.none if fields.empty?

      scope.where(values_of(fields).where(like(search)).arel.exists)
    end

    def like(text) = MetaValue.arel_table[:value].matches("%#{MetaValue.sanitize_sql_like(text.to_s)}%")

    def values_of(fields)
      MetaValue
        .where(meta_field_id: Array(fields).map(&:id))
        .where(MetaValue.arel_table[:meta_record_id].eq(MetaRecord.arel_table[:id]))
    end

    def stored(field, value) = field.numbered? ? {number: value} : {value: serialize(field, value)}

    def serialize(field, value) = FieldType.serialize(field.field_type, value)

    def sorted(table, scope, sort)
      field = sort && stored_field(table, sort["field_id"])
      return scope.order(key: :desc) if field.nil?

      column = field.numbered? ? "number" : "value"
      order = sort["dir"] == "desc" ? "DESC NULLS FIRST" : "ASC NULLS LAST"
      scope.joins(value_join("sorted", field)).order(Arel.sql("sorted.#{column} #{order}")).order(key: :desc)
    end

    def insert(table, typed, key: nil)
      key ? table.bump_key!(key + 1) : key = table.sequential_key!
      write_values(MetaRecord.create!(meta_table: table, key: key), table, typed)
      invalidate(table)
      find(table, key)
    end

    def write(table, key, typed)
      record = records(table).find_by!(key: key)
      write_values(record, table, typed)
      record.touch
      invalidate(table)
      find(table, key)
    end

    def remove(table, key)
      referencing = MetaRelation.where(target_table_id: table.id).select(:meta_field_id)
      MetaValue.where(meta_field_id: referencing, number: key).delete_all
      records(table).find_by!(key: key).destroy!
    end

    def write_values(record, table, typed)
      fields = table.fields.select { |field| typed.key?(field.name) }
      blank, present = fields.partition { |field| typed[field.name].nil? }
      MetaValue.where(meta_record_id: record.id, meta_field_id: blank.map(&:id)).delete_all if blank.any?
      return if present.empty?

      MetaValue.upsert_all(
        present.map { |field| MetaValue.row(record.id, field, typed[field.name]) },
        unique_by: %i[meta_record_id meta_field_id]
      )
    end
  end
end
