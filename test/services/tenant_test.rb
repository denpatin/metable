require "test_helper"

class TenantTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  test "companies can register at the same time" do
    names = %w[Alder Birch Cedar]
    companies = names.map { |name| Thread.new { Company.create!(name: name).tap(&:provision!) } }.map(&:value)

    assert_equal names.map(&:downcase), companies.map(&:slug)
    assert(companies.all? { |company| company.tenant.within { User.none? } })
  ensure
    RegistryRecord.reach do
      Company.where(name: names).find_each do |company|
        company.tenant.drop
        company.destroy!
      end
    end
  end
end
