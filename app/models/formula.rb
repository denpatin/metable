class Formula
  OPERATIONS = {"+" => "plus", "-" => "minus", "*" => "times", "/" => "divided_by"}.freeze

  def self.label(op) = I18n.t("formula.#{OPERATIONS.fetch(op, "plus")}")

  def self.options = OPERATIONS.keys.map { |op| [label(op), op] }

  def initialize(field)
    @field = field
    @options = field.options.is_a?(Hash) ? field.options : {}
  end

  def left = sibling(@options["left"])

  def right = sibling(@options["right"])

  def op = OPERATIONS.key?(@options["op"]) ? @options["op"] : "+"

  def constant
    raw = @options["constant"].to_s
    return nil if raw.blank?

    raw.match?(/\A-?\d+\z/) ? raw.to_i : raw.to_d
  end

  def complete? = left.present? && (right.present? || !constant.nil?)

  def text = "#{left&.label || "?"} #{Formula.label(op)} #{right&.label || constant}"

  def call(values)
    a = operand(values, left)
    b = right ? operand(values, right) : constant
    return nil if a.nil? || b.nil?

    apply(a, b)
  rescue NoMethodError, TypeError, FloatDomainError
    nil
  end

  private

  def apply(a, b)
    case op
    when "+"
      temporal?(a) ? a.to_date + b.to_i : a + b
    when "-"
      if temporal?(a)
        temporal?(b) ? (a.to_date - b.to_date).to_i : a.to_date - b.to_i
      else
        a - b
      end

    when "*"
      a * b
    when "/"
      b.zero? ? nil : (a.to_d / b).round(2)
    end
  end

  def sibling(id)
    return nil if id.blank?

    @siblings ||= @field.meta_table.fields.reject { |f| f.id == @field.id }.index_by(&:id)
    @siblings[id.to_i]
  end

  def operand(values, field)
    value = values[field.name]
    value.is_a?(String) ? nil : value
  end

  def temporal?(value) = value.respond_to?(:to_date) && !value.is_a?(Numeric)
end
