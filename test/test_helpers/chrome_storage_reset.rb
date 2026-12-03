# Capybara 3.40.0 ends every reset! with Storage.clearDataForOrigin for origin
# "*", which Chrome 158 and later reject, so every system test errors in
# teardown (teamcapybara/capybara#2865). This replaces only that call: cookies
# are cleared for every origin, local storage for the app's own origins.
#
# Applied only while Capybara is <= 3.40.0. Once a release fixes it, delete this
# file and its require in application_system_test_case.rb.
require "capybara/selenium/driver"

module ChromeStorageReset
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    return unless params[:storageTypes].to_s.split(",").include?("local_storage")

    port = Capybara.current_session.server.port
    [ "http://#{SystemSessionHelper::ACC_HOST}:#{port}", "http://127.0.0.1:#{port}" ].each do |origin|
      super(cmd, origin: origin, storageTypes: "local_storage")
    end
  end
end

if Gem.loaded_specs["capybara"].version <= Gem::Version.new("3.40.0")
  Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageReset)
end
