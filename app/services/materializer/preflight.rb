module Materializer
  class Preflight
    Problem = Data.define(:table, :field, :key, :value, :reason)
    SAFE_TYPES = %w[text long_text secret].freeze
    BATCH = 5000

    attr_reader :invalid, :dangling

    def initialize
      @invalid = []
      @dangling = []
      @keys = {}
    end

    def run
      MetaTable.includes(fields: {relation: :target_table}).find_each do |table|
        table.stored_fields.each do |field|
          next if SAFE_TYPES.include?(field.field_type)
          each_value(field) { |value, key| check(table, field, value, key) }
        end
      end

      self
    end

    def blocking? = invalid.any?

    def clean? = invalid.empty? && dangling.empty?

    def nulls
      (invalid + dangling).to_set { |p| [p.field.id, p.key] }
    end

    private

    def each_value(field, &block)
      MetaValue.where(meta_field_id: field.id).joins(:meta_record).in_batches(of: BATCH) do |batch|
        batch.pluck(:value, MetaRecord.arel_table[:key]).each(&block)
      end
    end

    def check(table, field, stored, key)
      value = FieldType.cast(field.field_type, stored)
      if (field.choice? && !field.choices.include?(value)) || (field.multi_choice? && (value - field.choices).any?)
        invalid << Problem.new(table:, field:, key:, value: stored, reason: I18n.t("values.errors.not_a_choice"))
      elsif field.reference? && !keys_of(field.target_table).include?(value)
        reason = I18n.t("values.errors.dangling", target: field.target_table.label)
        dangling << Problem.new(table:, field:, key:, value: stored, reason:)
      end

    rescue FieldType::CastError => e
      invalid << Problem.new(table:, field:, key:, value: stored, reason: e.message)
    end

    def keys_of(table)
      @keys[table.id] ||= MetaRecord.where(meta_table_id: table.id).pluck(:key).to_set
    end
  end
end
