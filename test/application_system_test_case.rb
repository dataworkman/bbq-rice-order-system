require "test_helper"
require "capybara/selenium/driver"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end

# Chrome 158 rejects Storage.clearDataForOrigin origin "*". Capybara 3.40.0
# still sends that on every reset, so system tests error in teardown.
# Remove this once a Capybara release includes the fallback (capybara#2868).
module ChromeResetWithoutWildcardOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    return unless params[:storageTypes].to_s.include?("local_storage")

    origin = Capybara.current_session.server.base_url
    super(cmd, { origin: origin, storageTypes: "local_storage" })
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcardOrigin)
