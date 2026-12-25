module Identifier
  MAX = 40

  def self.from(text, fallback:)
    base = ActiveSupport::Inflector.transliterate(text.to_s, "").downcase
    base = base.gsub(/[^a-z0-9]+/, "_").gsub(/\A_+|_+\z/, "").sub(/\A[^a-z]+/, "")
    base = fallback if base.blank?
    base[0, MAX]
  end

  def self.unique(candidate, taken:)
    return candidate unless taken.include?(candidate)

    n = 2
    n += 1 while taken.include?("#{candidate[0, MAX - 3]}_#{n}")
    "#{candidate[0, MAX - 3]}_#{n}"
  end
end
