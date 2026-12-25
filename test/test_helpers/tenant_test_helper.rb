module TenantTestHelper
  mattr_accessor :prepared

  def self.tenant = self.prepared ||= prepare

  def self.prepare
    company = Company.ready.find_by(slug: "acme") || Company.create!(name: "Acme").tap(&:provision!)
    project = company.tenant.within do
      Project.ready.find_by(slug: "main") || Project.create!(name: "Main").tap(&:provision!)
    end

    company.tenant.with(project_id: project.id).tap do |tenant|
      tenant.migrate
      allow_fixtures(tenant)
    end
  end

  def self.allow_fixtures(tenant)
    tenant.company.within do
      connection = ActiveRecord::Base.lease_connection
      role = connection.quote_table_name(tenant.role)
      connection.execute("GRANT UPDATE ON ALL SEQUENCES IN SCHEMA #{tenant.company.schema} TO #{role}")
    end
  end

  def run = TenantTestHelper.tenant.within { super }
end
