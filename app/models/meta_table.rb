class MetaTable < ApplicationRecord
  include Auditable

  NAME_FORMAT = /\A[a-z][a-z0-9_]{0,39}\z/
  AUDIT_IGNORE = %w[next_key].freeze

  has_many :fields, -> { order(:position, :id) }, class_name: "MetaField", inverse_of: :meta_table, dependent: false
  has_many :records, class_name: "MetaRecord", dependent: false
  has_many(
    :outgoing_relations,
    class_name: "MetaRelation",
    foreign_key: :source_table_id,
    inverse_of: :source_table,
    dependent: false
  )
  has_many(
    :incoming_relations,
    class_name: "MetaRelation",
    foreign_key: :target_table_id,
    inverse_of: :target_table,
    dependent: false
  )
  has_many :widgets, dependent: :destroy
  has_many_attached :files

  before_validation :derive_name
  validates :label, presence: true
  validates :name, presence: true, format: {with: NAME_FORMAT}, uniqueness: true

  before_destroy :destroy_dependents
  after_create { SchemaSync.table_created(self) }
  after_update { SchemaSync.table_renamed(name_before_last_save, name) if saved_change_to_name? }
  after_destroy { SchemaSync.table_dropped(self) }

  def sql_name = "mt_#{name}"

  def stored_fields = fields.select(&:stored?)

  def reference_fields = fields.select(&:reference?)

  def sequential_key!
    with_lock do
      key = next_key
      update_column(:next_key, key + 1)
      key
    end
  end

  def bump_key!(minimum)
    update_column(:next_key, minimum) if minimum > next_key
  end

  private

  def audit_subject = "entity"

  def audit_label = label

  def audit_table = destroyed? ? nil : self

  def derive_name
    self.name = Identifier.from(label, fallback: "entity") if name.blank?
    return unless new_record? || will_save_change_to_name?

    self.name = Identifier.unique(name, taken: MetaTable.where.not(id: id).pluck(:name))
  end

  def destroy_dependents
    MetaRelation.where(target_table_id: id).includes(:meta_field).find_each { |relation| relation.meta_field.destroy! }
    MetaField.where(meta_table_id: id).find_each { |field| field.destroy!(sync: false) }
    MetaValue.where(meta_record_id: MetaRecord.where(meta_table_id: id).select(:id)).delete_all
    MetaRecord.where(meta_table_id: id).delete_all
  end
end
