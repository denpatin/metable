require "test_helper"

class SignupFlowTest < ActionDispatch::IntegrationTest
  self.use_transactional_tests = false

  setup { enter("") }

  teardown do
    RegistryRecord.reach { Company.where.not(slug: "acme").to_a }.each do |company|
      company.tenant.within { Project.all.to_a.each(&:remove!) }
      company.tenant.drop
      RegistryRecord.reach { company.destroy! }
    end
  end

  def enter(place)
    reset!
    integration_session.default_url_options = {script_name: ""}
    @place = place
  end

  def at(path = "/") = "/#{@place}#{path}"

  def register(name, email: "ada@example.com", **site)
    enter("")
    post(
      "/signup",
      params: {user: {name: "Ada", email_address: email, password: "longenough"}, site: {name: name, **site}}
    )
    return if response.status == 422

    company = RegistryRecord.reach { Company.order(:id).last }
    @cookie = Rack::Utils.unescape(
      Array(response.headers["set-cookie"]).join(
        "
"
      )[/session_#{company.id}=([^;]+)/, 1]
    )
    @place = company.slug
    follow_redirect!
    company
  end

  def add_project(name) = post(at("/projects"), params: {project: {name: name}})

  test "the form speaks the language of the browser and refuses bad details before creating anything" do
    get "/", headers: {"HTTP_ACCEPT_LANGUAGE" => "de-DE,de;q=0.9"}

    assert_select "html[lang=de]"
    get "/", params: {locale: "ru"}

    assert_select "select[name='site[currency]'] option[selected][value=RUB]"
    count = RegistryRecord.reach { Company.count }

    assert_nil register("", email: "bad")
    assert_equal(count, RegistryRecord.reach { Company.count })
  end

  test "a company registers, gets its own address and creates projects" do
    company = register("Клиника Восход", locale: "ru", time_zone: "Asia/Taipei", currency: "TWD")

    assert_equal "klinikavoshod", company.slug
    assert_equal "/klinikavoshod/", request.path
    assert_select "html[lang=ru]"
    assert_select "header", text: /Клиника Восход/
    add_project("Склад")

    assert_redirected_to "/klinikavoshod-sklad/"
    get "/klinikavoshod-sklad/studio"

    assert_response :success
    assert_select "a[href='/klinikavoshod-sklad/studio/pages']"
    assert_equal "klinikavoshod2", register("Клиника Восход", locale: "ru").slug
  end

  test "companies and projects never see each other" do
    first = register("First")
    add_project("One")
    add_project("Two")
    post "/first-one/studio/entities", params: {meta_table: {label: "Secret"}}
    get "/first-two/studio/entities"

    assert_select "aside a", text: /Secret/, count: 0
    get "/first-one/studio/entities"

    assert_select "aside a", text: /Secret/
    stolen = @cookie
    second = register("Second", email: "eve@example.com")
    add_project("One")
    get "/second-one/studio/entities"

    assert_select "aside a", text: /Secret/, count: 0
    enter("second")
    cookies["session_#{second.id}"] = stolen
    get "/second-one/studio/entities"

    assert_redirected_to "/second-one/session/new"
    first.tenant.with(project_id: 1).within do
      [second.tenant, second.tenant.with(project_id: 1), first.tenant.with(project_id: 2)].each do |other|
        error = assert_raises(ActiveRecord::StatementInvalid) do
          ActiveRecord::Base.with_connection do |c|
            c.select_value("SELECT count(*) FROM #{other.schema}.#{other.project? ? "pages" : "users"}")
          end
        end

        assert_match "permission denied", error.message unless other.company_id == first.id && !other.project?
      end

      assert_raises(ActiveRecord::StatementInvalid) do
        ActiveRecord::Base.with_connection { |c| c.select_value("SELECT count(*) FROM public.companies") }
      end
    end
  end

  test "people open only the projects they were invited to" do
    company = register("Team")
    add_project("One")
    add_project("Two")
    post(
      "/team-one/studio/users",
      params: {user: {name: "Bob", email_address: "bob@example.com", password: "longenough", role: "user"}}
    )
    enter("team")
    post "/team/session", params: {email_address: "bob@example.com", password: "longenough"}
    follow_redirect!

    assert_select "a[href='/team-one/']"
    assert_select "a[href='/team-two/']", count: 0
    get "/team-two/app"

    assert_redirected_to "/team/"
    add_project("Three")

    assert_equal(2, company.tenant.within { Project.count })
  end

  test "deleting a project removes its data, files and database role" do
    company = register("Gone")
    add_project("One")
    tenant = company.tenant.within { Project.first.tenant }
    tenant.within { ActiveStorage::Blob.create_and_upload!(io: StringIO.new("x"), filename: "x.txt") }

    assert_predicate tenant.files, :exist?
    delete "/gone/projects/#{tenant.project_id}"

    assert_not tenant.files.exist?
    Tenant.registry do |c|
      assert_nil c.select_value("SELECT 1 FROM pg_namespace WHERE nspname = '#{tenant.schema}'")
      assert_nil c.select_value("SELECT 1 FROM pg_roles WHERE rolname = '#{tenant.role}'")
    end

    get "/gone-one/"

    assert_response :not_found
  end

  test "company names never collide with application addresses or contain the separator" do
    assert_equal "studio2", register("Studio").slug
    assert_equal "blueskyltd", register("Blue-Sky Ltd").slug
  end

  test "registration can be closed" do
    Rails.configuration.x.with(signup: "closed") do
      post(
        "/signup",
        params: {user: {name: "Ada", email_address: "a@example.com", password: "longenough"}, site: {name: "Late"}}
      )

      assert_redirected_to "/"
    end
  end

  test "an unknown company address is not found and the finder leads to a known one" do
    get "/find", params: {company: "acme"}

    assert_redirected_to "/acme/"
    get "/nobody"

    assert_response :not_found
  end

  test "addresses that need a company do not exist outside of one" do
    integration_session.default_url_options = {script_name: ""}
    ["/session/new", "/preference", "/logo", "/rails/active_storage/blobs/proxy/x/y"].each do |path|
      get path

      assert_response :not_found, path
    end
  end
end
