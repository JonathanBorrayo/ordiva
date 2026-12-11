require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Ordiva
  class Application < Rails::Application
    config.i18n.default_locale = :es
    config.time_zone = "America/Mexico_City"
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[assets tasks])
  end
end
