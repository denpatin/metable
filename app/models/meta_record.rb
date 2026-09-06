class MetaRecord < ApplicationRecord
  belongs_to :meta_table
  has_many :values, class_name: "MetaValue", dependent: :delete_all
end
