module Materializer
  class Verify
    Fingerprint = Data.define(:count, :digest)

    def initialize(source, target, nulls: Set.new)
      @source = source
      @target = target
      @nulls = nulls
    end

    def call(tables)
      tables.each do |table|
        expected = fingerprint(@source, table, @nulls)
        actual = fingerprint(@target, table, Set.new)
        if expected.count != actual.count
          raise Error, "#{table.label}: #{expected.count} rows expected, #{actual.count} copied"
        end

        raise Error, "#{table.label}: copied data does not match the source" if expected.digest != actual.digest
      end

      true
    end

    private

    def fingerprint(store, table, nulls)
      fields = table.stored_fields
      count = 0
      digest = 0
      store.each_row(table) do |row|
        count += 1
        digest ^= Digest::SHA256.digest(canonical(row, fields, nulls)).unpack1("Q>")
      end

      Fingerprint.new(count: count, digest: digest)
    end

    def canonical(row, fields, nulls)
      parts = fields.filter_map do |field|
        value = row.values[field.name]
        next if value.nil? || nulls.include?([field.id, row.key])
        next if value.is_a?(String) && !FieldType::TEXTUAL.include?(field.field_type)
        "#{field.name}=#{FieldType.serialize(field.field_type, value)}"
      end

      "#{row.key}|#{parts.join("|")}"
    end
  end
end
