module Demo
  class Workspace
    attr_reader :store, :today, :scale

    def initialize(scale: 1.0, verbose: false)
      @scale = scale
      @verbose = verbose
      @random = Random.new(20_260_906)
      @store = Store::Eav.new
      @fields = {}
      @files = 0
    end

    def call
      raise ArgumentError, "the workspace already has things or pages" if MetaTable.exists? || Page.exists?

      I18n.with_locale(self.class::LOCALE) do
        Time.use_zone(self.class::TIME_ZONE) do
          @today = Date.current
          ActiveRecord::Base.transaction { build }
          switches
        end
      end

      self
    ensure
      Current.reset
      Store.reset!
    end

    def summary
      records = MetaTable.all.sum { |table| MetaRecord.where(meta_table_id: table.id).count }
      "#{self.class.name.demodulize}: #{MetaTable.count} things, #{records} records, #{Page.count} pages, #{@files} files, " \
        "#{User.count} people. Sign in as admin@, manager@ or user@metable.local with the password \"#{PASSWORD}\"."
    end

    def field(table, label)
      @fields[[table.id, label]] ||= table.fields.find { |f| f.label == label } ||
        raise(ArgumentError, "#{table.label} has no detail #{label}")
    end

    private

    def switches
      as(User.admin.first) do
        logged(at(today - 21, 18, 40)) { Materializer::Apply.new(backup: true).call }
        logged(at(today - 21, 18, 52)) { Materializer::Revert.new(backup: true).call }
      end
    end

    def say(text)
      puts(text) if @verbose
    end

    def company(logo: nil, **attrs)
      Site.update(locale: self.class::LOCALE, **attrs)
      Site.store_logo("image/svg+xml", logo) if logo
    end

    def person(name, email, role, by: nil, locale: nil)
      user = User
        .create_with(name: name, role: role, password: PASSWORD, created_by: by, locale: locale)
        .find_or_create_by!(email_address: email)
      Membership.find_or_create_by!(user: user, project_id: Tenant.current.project_id)
      user
    end

    def thing(label)
      table = MetaTable.create!(label: label)
      yield Fields.new(table)
      table.reload
    end

    def add(table, by, time, attrs)
      row = as(by) { logged(time) { result!(table, store.create(table, values(table, attrs))) } }
      MetaRecord.where(meta_table_id: table.id, key: row.key).update_all(created_at: time, updated_at: time)
      row
    end

    def change(table, key, by, time, attrs)
      row = as(by) { logged(time) { result!(table, store.update(table, key, values(table, attrs))) } }
      MetaRecord.where(meta_table_id: table.id, key: key).update_all(updated_at: time)
      row
    end

    def remove(table, key, by, time)
      as(by) { logged(time) { store.destroy(table, key) } }
    end

    def restore(table, key, by, time)
      activity = Activity.where(meta_table_id: table.id, record_key: key, action: "destroy").recent.first
      as(by) { logged(time) { activity.undo(store) } }
    end

    def as(user)
      Current.session = Session.new(user: user)
      yield
    end

    def logged(time)
      before = Activity.maximum(:id) || 0
      result = yield
      Activity.where(id: (before + 1)..).update_all(created_at: time)
      result
    end

    def result!(table, result)
      raise ArgumentError, "#{table.label}: #{result.errors.map { |k, v| "#{k} #{v}" }.join(", ")}" unless result.ok?

      result.row
    end

    def values(table, attrs) = attrs.to_h { |label, value| [field(table, label).name, value] }

    def attach(table, name, type, data)
      blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new(data),
        filename: name,
        content_type: type,
        identify: false
      )
      table.files_attachments.create!(blob: blob)
      @files += 1
      Uploads.entry(blob)
    end

    def pdf(table, name, title, lines)
      attach(
        table,
        name,
        "application/pdf",
        Assets.pdf(title, lines, accent: self.class::ACCENT)
      )
    end

    def png(table, name, data) = attach(table, name, "image/png", data)

    def csv(table, name, rows) = attach(table, name, "text/csv", Assets.csv(rows))

    def page(title, slug:, visibility: "users", in_menu: true, period: nil)
      page = Page.create!(title: title, slug: slug, visibility: visibility, in_menu: in_menu, period: period)
      yield Blocks.new(page, self)
      page
    end

    def n(count) = [(count * scale).round, 1].max

    def at(date, hour, minute = 0) = Time.zone.local(date.year, date.month, date.day, hour, minute)

    def clock(date, from, to) = at(date, from + @random.rand(to - from), @random.rand(60))

    def pick(list) = list[@random.rand(list.size)]

    def chance(probability) = @random.rand < probability

    def between(low, high) = low + @random.rand(high - low + 1)

    def money(low, high, step = 0.5) = (between((low / step).round, (high / step).round) * step).round(2)

    def weighted(pairs)
      total = pairs.sum(&:last)
      point = @random.rand * total
      pairs.each do |value, weight|
        point -= weight
        return value if point <= 0
      end

      pairs.last.first
    end

    class Fields
      def initialize(table)
        @table = table
      end

      FieldType::TYPES.each do |type|
        define_method(type) do |label, arg = nil, required: false, currency: nil|
          add(type, label, arg, required, currency)
        end
      end

      private

      def add(type, label, arg, required, currency)
        attrs = {meta_table: @table, label: label, field_type: type, required: required}
        case type
        when "choice", "multi_choice"
          attrs[:choices] = arg
        when "reference"
          attrs[:target_table_id] = arg.id
        when "computed"
          left, op, right = arg
          attrs[:formula_left] = left.id
          attrs[:formula_op] = op
          right.is_a?(MetaField) ? attrs[:formula_right] = right.id : attrs[:formula_constant] = right
        end

        attrs[:currency] = currency if currency
        MetaField.create!(attrs)
      end
    end

    class Blocks
      RENAMES = {
        field: "field_id",
        group: "group_field_id",
        series: "series_field_id",
        rows: "row_field_id",
        cols: "col_field_id",
        sort: "sort_field_id",
        dir: "sort_dir",
        date: "date_field_id",
        columns: "field_ids",
        mine: "only_mine",
        create: "can_create",
        edit: "can_edit",
        delete: "can_delete",
        per: "per_page",
        submit: "submit_label",
        success: "success_message",
        page: "page_slug",
        chart: "chart_type"
      }.freeze
      FIELDS = %i[field group series rows cols sort].freeze

      def initialize(page, workspace)
        @page = page
        @workspace = workspace
        @x = 0
        @y = 0
        @height = 0
      end

      Widget::KINDS.each do |kind|
        define_method(kind) { |table = nil, **options| block(kind, table, **options) }
      end

      def row
        @y += @height
        @x = 0
        @height = 0
      end

      private

      def block(kind, table, w: nil, h: nil, x: nil, y: nil, upload: nil, **options)
        w ||= Widget::SIZES.fetch(kind).first
        h ||= Widget::SIZES.fetch(kind).last
        if x.nil?
          row if @x + w > Widget::COLUMNS
          x = @x
          y = @y
          @x += w
          @height = [@height, h].max
        end

        widget = @page.widgets.create!(
          kind: kind,
          meta_table: table,
          x: x,
          y: y,
          w: w,
          h: h,
          settings: settings(table, options)
        )
        widget.image.attach(io: StringIO.new(upload.last), filename: upload.first, content_type: "image/png") if upload

        widget
      end

      def settings(table, options)
        options.to_h { |key, value| [RENAMES.fetch(key, key.to_s), convert(table, key, value)] }
      end

      def convert(table, key, value)
        if FIELDS.include?(key)
          id_of(table, value)
        elsif key == :date
          value == :none ? "none" : id_of(table, value)
        elsif key == :columns
          value.map { |label| id_of(table, label) }
        elsif key == :filters
          value.map { |label, op, text| {"field_id" => id_of(table, label), "op" => op, "value" => text.to_s} }
        else
          value.to_s
        end
      end

      def id_of(table, label) = label == :added ? "added" : @workspace.field(table, label).id.to_s
    end
  end
end
