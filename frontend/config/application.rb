require_relative "boot"

require "rails"
# Intentionally NO active_record/railtie and NO active_storage/engine:
# The frontend tier has zero direct database access.
require "active_model/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

# Bundler.require loads propshaft, importmap-rails, turbo-rails, etc. in order
Bundler.require(*Rails.groups)

module ShopfrontFrontend
  class Application < Rails::Application
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[assets tasks])
    config.public_file_server.enabled = true
  end
end
