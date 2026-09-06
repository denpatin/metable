module CatalogTestHelper
  def build_library
    authors = MetaTable.create!(label: "Author")
    MetaField.create!(meta_table: authors, label: "Name", field_type: "text", required: true)
    MetaField.create!(meta_table: authors, label: "Born", field_type: "date")
    MetaField.create!(meta_table: authors, label: "Email", field_type: "email")
    books = MetaTable.create!(label: "Book")
    MetaField.create!(meta_table: books, label: "Title", field_type: "text", required: true)
    MetaField.create!(meta_table: books, label: "Author", field_type: "reference", target_table_id: authors.id)
    MetaField.create!(meta_table: books, label: "Pages", field_type: "integer")
    MetaField.create!(meta_table: books, label: "Price", field_type: "decimal")
    MetaField.create!(meta_table: books, label: "Available", field_type: "boolean")
    MetaField.create!(meta_table: books, label: "Genre", field_type: "choice", choices: %w[Novel Poetry])
    MetaField.create!(meta_table: books, label: "Added at", field_type: "datetime")
    MetaField.create!(meta_table: books, label: "Notes", field_type: "long_text")
    MetaField.create!(meta_table: books, label: "Rating", field_type: "rating")
    MetaField.create!(
      meta_table: books,
      label: "Formats",
      field_type: "multi_choice",
      choices: %w[Hardcover Paperback E-book]
    )
    [authors.reload, books.reload]
  end

  def seed_library(store, authors, books)
    tolstoy = store.create(authors, "name" => "Tolstoy", "born" => "1828-09-09").row
    pushkin = store.create(authors, "name" => "Pushkin", "born" => "1799-06-06").row
    war = store
      .create(
        books,
        "title" => "War and Peace",
        "author" => tolstoy.key,
        "pages" => "1225",
        "price" => "19.99",
        "available" => "true",
        "genre" => "Novel",
        "added_at" => "2026-01-02T10:00:00Z",
        "notes" => "Long"
      )
      .row
    onegin = store
      .create(
        books,
        "title" => "Eugene Onegin",
        "author" => pushkin.key,
        "pages" => "240",
        "price" => "9.5",
        "available" => "false",
        "genre" => "Poetry"
      )
      .row
    {tolstoy: tolstoy, pushkin: pushkin, war: war, onegin: onegin}
  end

  def field(table, name) = table.fields.find { |f| f.name == name }

  def connection = ActiveRecord::Base.lease_connection

  def queries
    count = 0
    counter = -> (_, _, _, _, payload) { count += 1 unless %w[SCHEMA TRANSACTION].include?(payload[:name]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { yield }
    count
  end
end
