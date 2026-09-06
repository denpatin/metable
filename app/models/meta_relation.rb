class MetaRelation < ApplicationRecord
  KINDS = %w[many_to_one].freeze

  belongs_to :meta_field, inverse_of: :relation
  belongs_to :source_table, class_name: "MetaTable", inverse_of: :outgoing_relations
  belongs_to :target_table, class_name: "MetaTable", inverse_of: :incoming_relations

  validates :kind, inclusion: {in: KINDS}
  validate :target_immutable, on: :update

  private

  def target_immutable
    errors.add(:target_table_id, :immutable) if target_table_id_changed?
  end
end
