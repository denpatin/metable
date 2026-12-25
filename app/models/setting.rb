class Setting < ApplicationRecord
  validates :name, presence: true, uniqueness: true

  BULKY = %w[site_logo].freeze

  def self.get(name) = all_values[name]

  def self.set(name, value) = store(name => value)

  def self.store(values)
    return if values.empty?

    upsert_all(values.map { |name, value| {name: name, value: value} }, unique_by: :name)
    all_values.merge!(values.except(*BULKY))
  end

  def self.all_values = Current.settings ||= Tenant.selected ? where.not(name: BULKY).pluck(:name, :value).to_h : {}
end
