require "active_storage/service/disk_service"

module ActiveStorage
  class Service::TenantDiskService < Service::DiskService
    def initialize(**) = super(root: nil, **)

    def root = Tenant.current.files.to_s
  end
end
