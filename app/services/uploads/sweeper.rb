module Uploads
  class Sweeper
    def initialize(before)
      @before = before
    end

    def call
      [*unreferenced, *ActiveStorage::Blob.unattached.where(created_at: ..@before)].each(&:purge).size
    end

    private

    def unreferenced
      known = referenced_ids
      ActiveStorage::Attachment
        .where(record_type: "MetaTable", name: "files", created_at: ..@before)
        .includes(:blob)
        .reject { |attachment| known.include?(attachment.blob_id) }
    end

    def referenced_ids
      MetaTable.includes(:fields).each_with_object(Set.new) do |table, ids|
        names = table.fields.select(&:files?).map(&:name)
        next if names.empty?

        Store.current.each_row(table) do |row|
          row.values.values_at(*names).flatten.grep(Hash).each { |entry| ids << entry["id"] }
        end
      end
    end
  end
end
