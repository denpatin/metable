class MetaField < ApplicationRecord
  include Auditable

  NAME_FORMAT = /\A[a-z][a-z0-9_]{0,39}\z/
  RESERVED = %w[id key created_at updated_at type].freeze
  AUDIT_IGNORE = %w[position].freeze

  belongs_to :meta_table, inverse_of: :fields
  has_one :relation, class_name: "MetaRelation", dependent: :destroy, inverse_of: :meta_field
  has_one :target_table, through: :relation
  has_many :values, class_name: "MetaValue", dependent: :delete_all

  attribute :target_table_id, :integer
  attribute :sync, :boolean, default: true
  attribute :formula_left, :integer
  attribute :formula_op, :string
  attribute :formula_right, :integer
  attribute :formula_constant, :decimal
  serialize :options, coder: JSON

  after_initialize :load_formula
  after_save { @formula = nil }
  before_validation :derive_name, :assign_position, :store_formula
  validates :label, presence: true
  validates :name, presence: true, format: {with: NAME_FORMAT}, uniqueness: {scope: :meta_table_id}
  validates :field_type, inclusion: {in: FieldType::TYPES}
  validate :name_not_reserved, :reference_target, :column_name_unique, :formula_complete

  after_create :create_relation_for_reference
  after_create { SchemaSync.field_added(self) if sync }
  after_update :sync_relation
  after_update { values.delete_all if saved_change_to_field_type? && computed? }
  after_update {
    if sync && (saved_change_to_name? || saved_change_to_field_type?)
      SchemaSync.field_changed(self, old_name: name_before_last_save, old_type: field_type_before_last_save)
    end
  }
  after_destroy { SchemaSync.field_removed(self) if sync }

  def destroy!(sync: true)
    self.sync = sync
    super()
  end

  def reference? = field_type == "reference"

  def choice? = field_type == "choice"

  def multi_choice? = field_type == "multi_choice"

  def files? = field_type == "files"

  def list? = FieldType::LISTS.include?(field_type)

  def with_choices? = FieldType::WITH_CHOICES.include?(field_type)

  def money? = field_type == "money"

  def currency = settings["currency"].presence || Site.currency

  def currency=(code)
    self.options = settings.merge("currency" => FieldType::CURRENCIES.key?(code.to_s) ? code.to_s : Site.currency)
  end

  def groupable? = FieldType::GROUPABLE.include?(field_type)

  def computed? = field_type == "computed"

  def stored? = !computed?

  def numeric? = FieldType::NUMERIC.include?(field_type)

  def dated? = FieldType::DATED.include?(field_type)

  def column_name
    return nil if computed?
    reference? ? "#{name}_id" : name
  end

  def choices = Array(options.is_a?(Hash) ? options["choices"] : options).map(&:to_s)

  def choices=(list)
    self.options = settings.merge("choices" => Array(list).map { |c| c.to_s.strip }.reject(&:blank?))
  end

  def choices_text = choices.join("\n")

  def choices_text=(text)
    self.choices = text.to_s.split(/\r?\n/)
  end

  def type_label = FieldType.label(field_type)

  def effective_target_table_id = relation&.target_table_id || target_table_id

  def formula = @formula ||= Formula.new(self)

  def formula_text = formula.text

  def compute(values) = formula.call(values)

  private

  def audit_subject = "parameter"

  def audit_label = "#{meta_table.label} · #{label}"

  def audit_table = meta_table

  def settings = options.is_a?(Hash) ? options : {"choices" => Array(options)}

  def load_formula
    return unless computed? && settings.key?("left")
    self.formula_left = options["left"]
    self.formula_op = options["op"]
    self.formula_right = options["right"]
    self.formula_constant = options["constant"]
  end

  def store_formula
    return unless computed?
    constant = formula_constant.nil? ? nil : (formula_constant == formula_constant.to_i ? formula_constant.to_i.to_s : formula_constant
      .to_s("F"))
    self.options = settings.merge(
      "left" => formula_left,
      "op" => Formula::OPERATIONS.key?(formula_op.to_s) ? formula_op : "+",
      "right" => formula_right,
      "constant" => constant
    )
    @formula = nil
  end

  def derive_name
    self.name = Identifier.from(label, fallback: "field") if name.blank?
    if new_record? || will_save_change_to_name?
      taken = MetaField.where(meta_table_id: meta_table_id).where.not(id: id).pluck(:name)
      self.name = Identifier.unique(name, taken: taken + RESERVED)
    end
  end

  def assign_position
    if new_record? && position.zero?
      self.position = (MetaField.where(meta_table_id: meta_table_id).maximum(:position) || -1) + 1
    end
  end

  def name_not_reserved
    errors.add(:name, :reserved) if RESERVED.include?(name) || MetaRecord.dangerous_attribute_method?(name.to_s)
  end

  def reference_target
    return unless reference?
    errors.add(:target_table_id, :blank) if effective_target_table_id.blank?
    if effective_target_table_id.present? && !MetaTable.exists?(effective_target_table_id)
      errors.add(:target_table_id, :missing)
    end
  end

  def column_name_unique
    return if meta_table_id.blank? || computed?
    clash = MetaField.where(meta_table_id: meta_table_id).where.not(id: id).any? { |f| f.column_name == column_name }
    errors.add(:name, :clash) if clash
  end

  def formula_complete
    return unless computed?
    errors.add(:base, :formula_left) if formula.left.nil?
    errors.add(:base, :formula_right) unless formula.complete?
  end

  def create_relation_for_reference
    return unless reference?
    create_relation!(source_table_id: meta_table_id, target_table_id: target_table_id, kind: "many_to_one")
  end

  def sync_relation
    return unless saved_change_to_field_type?
    if reference? && relation.nil?
      create_relation!(source_table_id: meta_table_id, target_table_id: target_table_id, kind: "many_to_one")
    elsif !reference? && relation
      relation.destroy!
      reload_relation
    end
  end
end
