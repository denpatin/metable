module Store
  class Sql < Base
    @models = {}
    @lock = Mutex.new

    def self.model_for(table)
      version = SchemaSync.version
      @lock.synchronize do
        if @models[:version] != version
          @models.clear
          @models[:version] = version
          ActiveRecord::Base.with_connection { |c| c.schema_cache.clear! }
        end

        @models[table.sql_name] ||= build_model(table)
      end
    end

    def self.build_model(table)
      class_name = "Dyn#{table.name.camelize}"
      Class.new(ApplicationRecord) do
        self.table_name = table.sql_name
        define_singleton_method(:name) { class_name }
      end
    end

    def model_for(table) = self.class.model_for(table)

    def all(table) = model_for(table).order(id: :desc).map { |record| build_row(table, record) }

    def each_batch(table, of: 500)
      model_for(table).in_batches(of: of) { |relation|
        yield relation.order(:id).map { |record| build_row(table, record) }
      }
    end

    def list(table, page: 1, per: 20, filters: [], sort: nil, search: nil)
      scope = apply_sort(table, scoped(table, filters, search), sort)
      page = [page.to_i, 1].max
      total = scope.count
      rows = scope.offset((page - 1) * per).limit(per).map { |record| build_row(table, record) }
      Page.new(rows: warm_rows(rows), total: total, page: page, per: per)
    end

    def find(table, key)
      record = model_for(table).find_by(id: key)
      record && build_row(table, record)
    end

    def count(table, filters: []) = scoped(table, filters, nil).count

    def aggregate(table, op, field, filters: [])
      scope = scoped(table, filters, nil)
      return scope.count if op == "count" || field.nil?
      column = field.column_name
      case op
      when "sum"
        scope.sum(column)
      when "avg"
        scope.average(column)
      when "min"
        scope.minimum(column)
      when "max"
        scope.maximum(column)
      end
    end

    private

    def rows_for_keys(table, keys) = model_for(table).where(id: keys).map { |record| build_row(table, record) }

    def text_rows(table, fields)
      names = fields.map(&:name)
      model_for(table).pluck(:id, *fields.map(&:column_name)).map { |id, *values|
        Row.new(table: table, key: id, values: names.zip(values).to_h, created_at: nil, updated_at: nil)
      }
    end

    def tuples(table, fields, filters)
      result = scoped(table, filters, nil).pluck(*fields.map(&:column_name))
      fields.size == 1 ? result.map { |value| [value] } : result
    end

    def insert(table, typed, key: nil)
      attrs = columns(table, typed)
      attrs["id"] = key if key
      record = model_for(table).create!(attrs)
      reset_sequence(table) if key
      invalidate(table)
      build_row(table, record.reload)
    end

    def write(table, key, typed)
      record = model_for(table).find(key)
      record.update!(columns(table, typed))
      invalidate(table)
      build_row(table, record.reload)
    end

    def remove(table, key)
      model_for(table).find(key).destroy!
    end

    def reset_sequence(table)
      ActiveRecord::Base.with_connection { |c|
        c.reset_pk_sequence!(table.sql_name) if c.respond_to?(:reset_pk_sequence!)
      }
    end

    def columns(table, typed)
      table.fields.select { |f| f.stored? && typed.key?(f.name) }.to_h { |f|
        [f.column_name, FieldType.dump(f.field_type, typed[f.name])]
      }
    end

    def build_row(table, record)
      data = table.fields.to_h { |field|
        [field.name, field.stored? ? FieldType.load(field.field_type, record[field.column_name]) : nil]
      }
      finalize(
        Row.new(
          table: table,
          key: record.id,
          values: data,
          created_at: record.created_at,
          updated_at: record.updated_at
        )
      )
    end

    def scoped(table, filters, search)
      model = model_for(table)
      scope = model.all
      resolve_filters(table, filters).each do |field, op, value|
        column = field && model.arel_table[field.column_name]
        textual = field && FieldType::TEXTUAL.include?(field.field_type)
        scope = case op
        when "mine"
          scope.where(id: value)
        when "within"
          scope.where(field.column_name => value.bounds(field))
        when "eq"
          scope.where(field.column_name => value)
        when "ne"
          scope.where(column.not_eq(value).or(column.eq(nil)))
        when "contains"
          scope.where(column.matches("%#{model.sanitize_sql_like(value.to_s)}%"))
        when "gt"
          scope.where(column.gt(value))
        when "lt"
          scope.where(column.lt(value))
        when "empty"
          scope.where(field.column_name => textual ? [nil, ""] : nil)
        when "present"
          scope.where.not(field.column_name => textual ? [nil, ""] : nil)
        else
          scope
        end
      end

      if search.present?
        fields = textual_fields(table)
        unless fields.empty?
          pattern = "%#{model.sanitize_sql_like(search.to_s)}%"
          scope = scope.where(fields.map { |f| model.arel_table[f.column_name].matches(pattern) }.reduce(:or))
        end
      end

      scope
    end

    def apply_sort(table, scope, sort)
      model = model_for(table)
      field = sort && table.fields.find { |f| f.id == sort["field_id"].to_i && f.stored? }
      return scope.order(id: :desc) if field.nil?
      column = model.arel_table[field.column_name]
      scope.order(sort["dir"] == "desc" ? column.desc.nulls_first : column.asc.nulls_last).order(id: :desc)
    end
  end
end
