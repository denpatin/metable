class DataState < ApplicationRecord
  def self.current = Current.data_state ||= first || create!
end
