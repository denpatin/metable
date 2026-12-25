require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1000]

  setup { default_url_options[:script_name] = "/acme-main" }

  def sign_in_through_form(user)
    visit(new_session_path)
    fill_in("email_address", with: user.email_address)
    fill_in("password", with: "password")
    click_button("Sign in")

    assert_selector("header", text: user.name)
  end

  def drag(selector, dx, dy, steps: 10, attempts: 3)
    attempts.times do
      assert_selector(".grid-stack.ui-droppable")
      action = page.driver.browser.action.move_to(find(selector).native).click_and_hold.move_by(4, 4)
      steps.times { action = action.pause(duration: 0.1).move_by(dx / steps, dy / steps, duration: 0) }
      action.pause(duration: 0.2).release.perform
      return if page.has_no_css?(".ui-draggable-dragging", wait: 2)

      visit(current_url)
    end

    flunk("drag of #{selector} never completed")
  end
end
