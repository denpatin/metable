require "test_helper"

class DemoTest < ActionDispatch::IntegrationTest
  setup { @backups = Dir.glob(Backup::DIR.join("*")) }

  teardown { (Dir.glob(Backup::DIR.join("*")) - @backups).each { |path| FileUtils.rm_rf(path) } }

  Demo::LOCALES.each_key do |locale|
    test "#{locale} demo shows every kind of value, block and filter, and every page renders" do
      Demo.load(locale, scale: 0.15)
      assert_equal 9, MetaTable.count
      assert_equal FieldType::TYPES.sort, MetaField.distinct.pluck(:field_type).sort
      assert_equal(
        Formula::OPERATIONS.keys.sort,
        MetaField.where(field_type: "computed").map { |f| f.formula.op }.uniq.sort
      )
      assert_equal Widget::KINDS.sort, Widget.distinct.pluck(:kind).sort
      assert_equal Page::VISIBILITIES.sort, Page.distinct.pluck(:visibility).sort
      assert Page.exists?(in_menu: false)
      assert Page.where.not(period: nil).exists?
      ops = Widget.all.flat_map(&:filters).map { |f| f["op"] }.uniq
      %w[eq ne gt empty within].each { |op| assert_includes ops, op }
      assert Widget.where(kind: "image").any? { |w| w.image.attached? }
      assert Widget.all.any?(&:only_mine?)
      assert Widget.all.any?(&:compare?)
      assert Widget.all.any? { |w| w.series_field }
      assert_equal DataMode::METABLE, DataMode.current
      assert_equal %w[apply revert], Activity.where(subject: "database").order(:id).pluck(:action)
      assert Activity.exists?(action: "restore")
      assert Activity.exists?(action: "destroy", subject: "record")
      assert_operator ActiveStorage::Blob.count, :>, 20
      assert User.exists?(role: "user", locale: %w[de en])
      assert_equal 3, User.where(email_address: %w[admin@metable.local manager@metable.local user@metable.local]).count

      user = User.find_by!(email_address: "user@metable.local")
      sign_in_as user
      Page.ordered.each do |page|
        get app_page_path(page)
        assert_response(page.visible_to?(user) ? :success : :not_found)
      end

      sign_out
      sign_in_as User.find_by!(email_address: "manager@metable.local")
      Page.ordered.each do |page|
        get app_page_path(page)
        assert_response :success
        get app_page_path(page, period: "year") if page.period
        assert_response :success
        get builder_studio_page_path(page)
        assert_response :success
      end

      stat = Widget.where(kind: "stat").joins(:page).find { |w| w.page.period.present? }
      get app_widget_records_path(stat.page, stat, period: "quarter")
      assert_response :success
      MetaTable.find_each do |table|
        get studio_entities_path(entity: table.id)
        assert_response :success
        get studio_entity_records_path(table)
        assert_response :success
      end

      [studio_pages_path, studio_activities_path, studio_database_path, studio_users_path, studio_site_path].each do |
          path
        |
        get path
        assert_response :success
      end
    end
  end
end
