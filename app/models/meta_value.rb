class MetaValue < ApplicationRecord
  belongs_to :meta_record
  belongs_to :meta_field
end
