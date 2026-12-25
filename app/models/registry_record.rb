class RegistryRecord < ActiveRecord::Base
  self.abstract_class = true
  connects_to database: {writing: :primary}

  def self.reach(&) = connected_to(role: :writing, shard: :default, &)
end
