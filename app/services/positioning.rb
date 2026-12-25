module Positioning
  extend self

  def move(records, id, direction)
    index = records.index { |record| record.id == id.to_i }
    return records if index.nil?

    other = direction == "up" ? index - 1 : index + 1
    return records unless other.between?(0, records.size - 1)

    records[index], records[other] = records[other], records[index]
    records.first.class.transaction { records.each_with_index { |record, i| record.update_column(:position, i) } }
    records
  end
end
