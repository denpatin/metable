class Page < ApplicationRecord
  include Auditable

  VISIBILITIES = %w[users managers].freeze
  AUDIT_IGNORE = %w[position].freeze

  has_many :widgets, -> { order(:y, :x, :id) }, inverse_of: :page, dependent: :destroy

  before_validation :derive_slug, :assign_position
  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true, format: {with: /\A[a-z0-9][a-z0-9_-]*\z/}
  validates :visibility, inclusion: {in: VISIBILITIES}
  validates :period, inclusion: {in: Period::PRESETS}, allow_nil: true
  normalizes :period, with: -> (value) { value.presence }

  scope :ordered, -> { order(:position, :id) }
  scope :in_menu, -> { where(in_menu: true) }

  def self.visibility_label(visibility) = I18n.t("pages.visibilities.#{visibility}")

  def self.visibility_options = VISIBILITIES.map { |v| [visibility_label(v), v] }

  def visible_to?(user)
    visibility == "users" || user.manager_or_above?
  end

  def visibility_label = self.class.visibility_label(visibility)

  def to_param = slug

  private

  def audit_subject = "page"

  def audit_label = title

  def derive_slug
    self.slug = Identifier.from(title, fallback: "page").tr("_", "-") if slug.blank?
    return unless new_record? || will_save_change_to_slug?

    self.slug = Identifier.unique(slug, taken: Page.where.not(id: id).pluck(:slug))
  end

  def assign_position
    self.position = (Page.maximum(:position) || -1) + 1 if new_record? && position.zero?
  end
end
