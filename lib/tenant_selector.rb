class TenantSelector
  NOT_FOUND = [404, {"content-type" => "text/html; charset=utf-8"}].freeze

  def self.in(*scopes) = -> (request) { scopes.include?(request.env["metable.scope"]) }

  def initialize(app)
    @app = app
  end

  def call(env)
    segment = env["PATH_INFO"].delete_prefix("/").split("/", 2).first.to_s
    slug, project_slug = segment.split("-", 2)
    company = RegistryRecord.reach { Company.ready.find_by(slug: slug) } if slug.present?
    return Tenant.none { serve(env, :registry) } if company.nil?

    env["metable.company"] = company
    company.tenant.within do
      next nest(env, segment, :company) if project_slug.nil?

      project = Project.ready.find_by(slug: project_slug)
      next [*NOT_FOUND, [Rails.public_path.join("404.html").read]] if project.nil?

      project.tenant.within { nest(env, segment, :project) }
    end
  end

  private

  def nest(env, segment, scope)
    script, path = env.values_at("SCRIPT_NAME", "PATH_INFO")
    env["SCRIPT_NAME"] = "#{script}/#{segment}"
    env["PATH_INFO"] = path.delete_prefix("/#{segment}").presence || "/"
    serve(env, scope)
  ensure
    env["SCRIPT_NAME"] = script
    env["PATH_INFO"] = path
  end

  def serve(env, scope)
    env["metable.scope"] = scope
    @app.call(env)
  end
end
