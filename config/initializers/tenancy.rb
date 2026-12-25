module TenantJobs
  def serialize = super.merge("tenant" => Tenant.selected&.to_h&.stringify_keys)

  def deserialize(data)
    super
    @tenant = data["tenant"]
  end

  def perform_now
    return super if @tenant.nil?

    Tenant.new(**@tenant.symbolize_keys).within { super }
  end
end

ActiveSupport.on_load(:active_job) { prepend(TenantJobs) }
