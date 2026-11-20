# frozen_string_literal: true

Rails.application.config.to_prepare do
  Docuseal.key = ENV.fetch('DOCUSEAL_API_KEY', nil)
  Docuseal.url = DocusealIntegration.api_url
end
