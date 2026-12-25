require "test_helper"

class LocalesTest < ActiveSupport::TestCase
  LOCALES = %w[en ru zh-TW de].freeze

  def keys(hash, prefix = nil)
    hash.flat_map do |key, value|
      path = [prefix, key].compact.join(".")
      value.is_a?(Hash) && !plural?(value) ? keys(value, path) : [path]
    end
  end

  def plural?(hash) = hash.keys.all? { |k| %w[zero one two few many other].include?(k.to_s) }

  def tree(locale) = YAML.load_file(Rails.root.join("config/locales/#{locale}.yml")).fetch(locale)

  test "every locale defines the same keys as English" do
    english = keys(tree("en")).sort

    LOCALES.each { |locale| assert_equal english, keys(tree(locale)).sort, locale }
  end

  test "every kind of value, block and action has a label in every locale" do
    LOCALES.each do |locale|
      I18n.with_locale(locale) do
        FieldType::TYPES.each do |type|
          assert_predicate FieldType.label(type), :present?
          assert_predicate FieldType.hint(type), :present?
        end

        FieldType::GROUPS.each_key { |group| assert_predicate FieldType.group_label(group), :present? }
        Widget::KINDS.each { |kind| assert_predicate Widget.kind_label(kind), :present? }
        Activity::ACTIONS.each { |action| assert_predicate Activity.action_label(action), :present? }
        Store::OPERATORS.each { |op| assert_predicate Store.operator_label(op), :present? }
        Formula::OPERATIONS.each_key { |op| assert_predicate Formula.label(op), :present? }
        Uploads::KINDS.each { |kind| assert_predicate Uploads.kind_label(kind), :present? }
        Period::FILTER_PRESETS.each { |key| assert_predicate Period.label(key), :present? }
        Widget::ACTIONS.each { |key| assert_predicate I18n.t("widgets.actions.#{key}"), :present? }
        User.roles.each_key { |role| assert_predicate I18n.t("roles.#{role}"), :present? }
      end
    end
  end

  test "site locales match the available locales" do
    assert_equal I18n.available_locales.map(&:to_s).sort, Site::LOCALES.keys.sort
  end

  test "values are displayed in the language and formats of the locale" do
    I18n.with_locale(:de) do
      assert_equal "1.234,50 €", FieldType.display("money", BigDecimal("1234.5"), currency: "EUR")
      assert_equal "06.05.2026", FieldType.display("date", Date.new(2026, 5, 6))
      assert_equal "Ja", FieldType.display("boolean", true)
    end

    I18n.with_locale(:ru) do
      assert_equal "1 234,50 ₽", FieldType.display("money", BigDecimal("1234.5"), currency: "RUB")
      assert_equal "Нет", FieldType.display("boolean", false)
    end

    I18n.with_locale(:"zh-TW") do
      assert_equal "NT$1,234.50", FieldType.display("money", BigDecimal("1234.5"), currency: "TWD")
      assert_equal "2026/05/06", FieldType.display("date", Date.new(2026, 5, 6))
    end
  end
end
