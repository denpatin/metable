module Store
  class Sql < Base
    MODE = DataMode::MATERIALIZED
    MODELS = Concurrent::Map.new
    Catalog = Data.define(:version, :models)

    def self.model_for(table)
      catalog(Tenant.current.schema, SchemaSync.version).models.compute_if_absent(table.sql_name) do
        build_model(table)
      end
    end

    def self.catalog(schema, version)
      MODELS.compute(schema) do |known|
        next known if known && known.version == version

        ActiveRecord::Base.with_connection { |c| c.schema_cache.clear! }
        Catalog.new(version: version, models: Concurrent::Map.new)
      end
    end

    def self.build_model(table)
      class_name = "Dyn#{table.name.camelize}"
      Class.new(ApplicationRecord) do
        self.table_name = table.sql_name
        self.time_zone_aware_types = [:datetime]
        define_singleton_method(:name) { class_name }
      end
    end

    private_class_method :catalog, :build_model

    delegate :model_for, to: :class

    def all(table) = read(table, model_for(table).order(id: :desc))

    def each_batch(table, of: 500)
      model_for(table).in_batches(of: of) { |relation| yield read(table, relation.order(:id)) }
    end

    def counts(tables) = tables.to_h { |table| [table.id, count(table)] }

    def find(table, key) = read(table, model_for(table).where(id: key)).first

    def next_key(table)
      model_for(table).with_connection do |c|
        c.select_value("SELECT last_value + is_called::int FROM #{sequence(c, table)}")
      end
    end

    def raise_next_key(table, minimum)
      return if next_key(table) >= minimum

      model_for(table).with_connection do |c|
        c.select_value("SELECT setval(#{c.quote(sequence(c, table))}, #{Integer(minimum)}, false)")
      end
    end

    private

    def sequence(connection, table) = connection.default_sequence_name(table.sql_name, "id")

    def read(table, scope)
      scope.map do |record|
        values = table.fields.to_h do |field|
          [field.name, field.stored? ? FieldType.load(field.field_type, record[field.column_name]) : nil]
        end

        finalize(Row.new(table:, key: record.id, values:, created_at: record.created_at, updated_at: record.updated_at))
      end
    end

    def rows_for_keys(table, keys) = read(table, model_for(table).where(id: keys))

    def text_rows(table, fields)
      names = fields.map(&:name)
      model_for(table).pluck(:id, *fields.map(&:column_name)).map do |id, *values|
        Row.new(table: table, key: id, values: names.zip(values).to_h, created_at: nil, updated_at: nil)
      end
    end

    def measure(scope, op, field)
      calculation = {"sum" => :sum, "avg" => :average, "min" => :minimum, "max" => :maximum}.fetch(op)
      scope.calculate(calculation, field.column_name)
    end

    def tallies(scope, groups, field, bucket)
      grouped = groups.reduce(scope) { |relation, group| grouped(relation, group, bucket) }
      keys = groups.zip(grouped.group_values).map { |group, value| group.dated? ? Arel.sql(value) : value }
      grouped.pluck(*keys, *measures(scope, field)).to_h do |values|
        key = groups.map { |group| group.dated? ? values.shift.to_date : values.shift }
        [[key.first, key[1]], tally(scope, field, *values)]
      end
    end

    def measures(scope, field)
      column = field && scope.arel_table[field.column_name]
      [Arel.star.count, *(column && [column.count, column.sum, column.minimum, column.maximum])]
    end

    def tally(scope, field, rows, size = 0, *numbers)
      type = field && scope.model.type_for_attribute(field.column_name)
      sum, min, max = numbers.map { |number| type.deserialize(number) }
      Tally.new(rows: rows, size: size, sum: sum, min: min, max: max)
    end

    def grouped(relation, field, bucket)
      return relation.group(field.column_name) unless field.dated?

      zone = field.date? ? false : Time.zone
      relation.group_by_period(bucket, field.column_name, series: false, time_zone: zone)
    end

    def insert(table, typed, key: nil)
      raise_next_key(table, key + 1) if key
      record = model_for(table).create!({**columns(table, typed), **(key ? {"id" => key} : {})})
      invalidate(table)
      find(table, record.id)
    end

    def write(table, key, typed)
      model_for(table).find(key).update!(columns(table, typed))
      invalidate(table)
      find(table, key)
    end

    def remove(table, key) = model_for(table).find(key).destroy!

    def columns(table, typed)
      table.fields.select { |field| field.stored? && typed.key?(field.name) }.to_h do |field|
        [field.column_name, FieldType.dump(field.field_type, typed[field.name])]
      end
    end

    def scoped(table, filters, search = nil)
      model = model_for(table)
      scope = resolve_filters(table, filters).reduce(model.all) do |relation, (field, op, value)|
        op == "keys" ? relation.where(id: value) : filtered(relation, field, op, value)
      end

      search.present? ? searched(table, scope, search) : scope
    end

    def searched(table, scope, search)
      matches = textual_fields(table).map { |field| like(scope.arel_table[field.column_name], search) }
      matches.empty? ? scope.none : scope.where(matches.reduce(:or))
    end

    def filtered(scope, field, op, value)
      column = scope.arel_table[field.column_name]
      blank = field.textual? ? [nil, ""] : nil
      case op
      when "within"
        scope.where(field.column_name => bounds(field, value))
      when "eq"
        scope.where(field.column_name => value)
      when "ne"
        scope.where(column.not_eq(value).or(column.eq(nil)))
      when "gt", "lt"
        scope.where(column.public_send(op, value))
      when "contains"
        scope.where(like(column, value))
      when "empty"
        scope.where(field.column_name => blank)
      else
        scope.where.not(field.column_name => blank)
      end
    end

    def like(column, text) = column.matches("%#{ActiveRecord::Base.sanitize_sql_like(text.to_s)}%")

    def sorted(table, scope, sort)
      field = sort && stored_field(table, sort["field_id"])
      return scope.order(id: :desc) if field.nil?

      column = scope.arel_table[field.column_name]
      scope.order(sort["dir"] == "desc" ? column.desc.nulls_first : column.asc.nulls_last).order(id: :desc)
    end
  end
end
