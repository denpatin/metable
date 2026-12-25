require "application_system_test_case"

class FirstRunTest < ApplicationSystemTestCase
  self.use_transactional_tests = false

  teardown do
    company = RegistryRecord.reach { Company.find_by(slug: "bakery") }
    next if company.nil?

    company.tenant.within { Project.all.to_a.each(&:remove!) }
    company.tenant.drop
    RegistryRecord.reach { company.destroy! }
  end

  test "a company registers and lands in its first project" do
    visit "/"
    fill_in "site[name]", with: "Bakery"
    fill_in "user[name]", with: "Ada"
    fill_in "user[email_address]", with: "ada@example.com"
    fill_in "user[password]", with: "longenough"
    click_button "Create workspace"

    assert_current_path "/bakery/"
    fill_in "project[name]", with: "Main shop"
    click_button "Create"

    assert_current_path "/bakery-main-shop/studio"
    assert_selector "header", text: "Ada"
    assert_selector "a", text: "People"
  end
end
