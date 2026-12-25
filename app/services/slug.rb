module Slug
  def self.from(text, fallback:, taken:, separator: "-")
    base = Identifier.from(text, fallback: fallback).tr("_", "-")[0, 26].delete_suffix("-").gsub("-", separator)
    return base unless taken.include?(base)

    "#{base}#{separator}#{(2..).find { |n| taken.exclude?("#{base}#{separator}#{n}") }}"
  end
end
