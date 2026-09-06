class Setting < ApplicationRecord
  validates :name, presence: true, uniqueness: true

  def self.get(name) = all_values[name]

  def self.set(name, value)
    record = find_or_initialize_by(name: name)
    record.update!(value: value)
    all_values[name] = record.value
    value
  end

  def self.all_values = Current.settings ||= pluck(:name, :value).to_h
end
