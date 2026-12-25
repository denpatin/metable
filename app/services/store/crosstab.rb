module Store
  class Crosstab
    def initialize(store, row_field, col_field, op:, bucket:, limit:)
      @store = store
      @row_field = row_field
      @col_field = col_field
      @op = op
      @bucket = bucket
      @limit = limit
    end

    def call(cells)
      rows = keep(@row_field, Tally.totals(cells, &:first))
      cols = @col_field ? keep(@col_field, Tally.totals(cells, &:last)) : [nil]
      merged = Tally.totals(cells) { |row, col| [rows.include?(row) ? row : OTHER, cols.include?(col) ? col : OTHER] }
      summary(merged, rows, cols)
    end

    private

    def summary(merged, rows, cols)
      by_row = Tally.totals(merged, &:first)
      by_col = Tally.totals(merged, &:last)
      rows += [OTHER] if by_row.key?(OTHER)
      cols += [OTHER] if by_col.key?(OTHER)
      Summary.new(
        rows: groups(@row_field, rows),
        cols: groups(@col_field, cols),
        cells: rows.product(cols).index_with { |pair| merged.fetch(pair, nil)&.value(@op) },
        row_totals: rows.index_with { |row| by_row[row].value(@op) },
        col_totals: cols.index_with { |col| by_col[col].value(@op) },
        total: Tally.totals(merged) { :all }[:all].value(@op)
      )
    end

    def keep(field, totals)
      return totals.keys.compact.sort.last(@limit) if field.dated?

      totals.sort_by { |key, tally| [-(tally.value(@op) || 0).to_f, key.to_s] }.first(@limit).map(&:first)
    end

    def groups(field, keys)
      return keys.map { |key| Group.new(key: key, label: nil) } if field.nil?

      @store.warm_labels(field.target_table, keys) if field.reference?
      keys.map { |key| Group.new(key: key, label: label(field, key)) }
    end

    def label(field, key)
      return I18n.t("widgets.other") if key == OTHER
      return I18n.t("widgets.empty_group") if key.nil?
      return date_label(key) if field.dated?
      return @store.label_for_key(field.target_table, key) if field.reference?

      FieldType.display(field.field_type, key)
    end

    def date_label(date)
      case @bucket
      when "day"
        I18n.l(date, format: :short)
      when "year"
        date.year.to_s
      else
        I18n.l(date, format: :month)
      end
    end
  end
end
