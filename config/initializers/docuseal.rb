# frozen_string_literal: true

Rails.application.config.to_prepare do
  Docuseal.key = DocusealUtils::API_KEY
  Docuseal.url = DocusealUtils::API_URL
end
