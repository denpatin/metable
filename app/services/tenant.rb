class Tenant < Data.define(:company_id, :project_id)
  class Missing < StandardError
  end

  GUARD = Monitor.new
  USED = Hash.new(0)
  OWNER = ActiveRecord::Base
  MIGRATION_LOCK = 7_250_118
  SCHEMA = /\Ac(\d+)(?:_p(\d+))?\z/

  def self.selected
    match = SCHEMA.match(OWNER.current_shard.to_s)
    new(company_id: match[1].to_i, project_id: match[2]&.to_i) if match
  end

  def self.current = selected || raise(Missing, "no company or project selected")

  def self.database = OWNER.configurations.configs_for(env_name: Rails.env, name: "primary")

  def self.registry
    RegistryRecord.reach { RegistryRecord.with_connection { |c| c.transaction { yield c } } }
  end

  def self.none(&) = OWNER.connected_to(role: :writing, shard: :default, &)

  def self.disconnect(name)
    USED.delete(name)
    OWNER.connection_handler.remove_connection_pool(OWNER.name, role: :writing, shard: name.to_sym)
  end

  def self.each(&)
    companies = none { Company.ready.order(:id).to_a }
    companies.each do |company|
      yield company.tenant
      company.tenant.within { Project.ready.order(:id).map(&:tenant) }.each(&)
    end
  end

  def company = with(project_id: nil)

  def project? = !project_id.nil?

  def schema = project? ? "c#{company_id}_p#{project_id}" : "c#{company_id}"

  def role = "#{Tenant.database.database}_#{schema}"

  def files = Rails.root.join(Rails.configuration.x.files, "c#{company_id}", *("p#{project_id}" if project?))

  def within(&)
    acquire
    Current.set(**Current::TENANT) do
      OWNER.connected_to(role: :writing, shard: shard) { returning_connection(&) }
    end

  ensure
    release
  end

  def create
    Tenant.registry do |c|
      name = c.quote_table_name(role)
      unless role?(c)
        c.execute("CREATE ROLE #{name} NOLOGIN")
        c.execute("GRANT #{name} TO CURRENT_USER WITH SET TRUE, INHERIT FALSE")
      end

      c.execute("CREATE SCHEMA IF NOT EXISTS #{schema} AUTHORIZATION #{name}")
    end

    migrate
  end

  def migrate
    share_company if project?
    Tenant.registry do |c|
      c.execute("SELECT pg_advisory_xact_lock(#{MIGRATION_LOCK})")
      within { OWNER.with_connection { |own| migrate_schema(own) } }
    end
  end

  def drop
    GUARD.synchronize { Tenant.disconnect(schema) }
    withdraw_company if project?
    Tenant.registry do |c|
      if role?(c)
        name = c.quote_table_name(role)
        c.execute("SET LOCAL ROLE #{name}")
        c.execute("DROP SCHEMA IF EXISTS #{schema} CASCADE")
        c.execute("RESET ROLE")
        c.execute("DROP ROLE #{name}")
      end
    end

    FileUtils.rm_rf(files)
  end

  private

  def migrate_schema(connection)
    path = connection.schema_search_path
    connection.schema_search_path = schema
    ActiveRecord::MigrationContext.new(Rails.root.join("db", project? ? "project" : "company").to_s).migrate
  ensure
    connection.schema_search_path = path
    connection.schema_cache.clear!
  end

  def shard = schema.to_sym

  def role?(c) = c.select_value("SELECT 1 FROM pg_roles WHERE rolname = #{c.quote(role)}").present?

  def withdraw_company
    company.within do
      OWNER.with_connection do |c|
        next unless role?(c)

        name = c.quote_table_name(role)
        parent = company.schema
        c.execute("REVOKE ALL ON ALL TABLES IN SCHEMA #{parent} FROM #{name}")
        c.execute("REVOKE ALL ON ALL SEQUENCES IN SCHEMA #{parent} FROM #{name}")
        c.execute("REVOKE ALL ON SCHEMA #{parent} FROM #{name}")
      end
    end
  end

  def share_company
    company.within do
      OWNER.with_connection do |c|
        name = c.quote_table_name(role)
        parent = company.schema
        c.execute("GRANT USAGE ON SCHEMA #{parent} TO #{name}")
        c.execute("GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES ON ALL TABLES IN SCHEMA #{parent} TO #{name}")
        c.execute("GRANT USAGE ON ALL SEQUENCES IN SCHEMA #{parent} TO #{name}")
      end
    end
  end

  def returning_connection
    pool = OWNER.connection_pool
    held = pool.active_connection?
    yield
  ensure
    pool.release_connection unless held
  end

  def acquire
    GUARD.synchronize do
      count = USED.delete(schema)
      connect if count.nil?
      USED[schema] = count.to_i + 1
      evict
    end
  end

  def release = GUARD.synchronize { USED[schema] -= 1 if USED[schema].to_i.positive? }

  def evict
    excess = USED.size - Rails.configuration.x.project_pools
    return unless excess.positive?

    USED.select { |_, count| count.zero? }.keys.first(excess).each { |name| Tenant.disconnect(name) }
  end

  def connect
    path = [schema, *(company.schema if project?)].join(",")
    config = Tenant.database.configuration_hash.merge(options: "-c role=#{role} -c search_path=#{path}")
    OWNER.connection_handler.establish_connection(config, owner_name: OWNER, role: :writing, shard: shard)
  end
end
