# frozen_string_literal: true

module DocusealIntegration
  CLOUD_HOSTS = %w[docuseal.com docuseal.eu].freeze

  module_function

  def configured?
    ENV['DOCUSEAL_API_KEY'].present? && ENV['DOCUSEAL_USER_EMAIL'].present?
  end

  def host
    ENV.fetch('DOCUSEAL_HOST', 'docuseal.com')
  end

  def cloud?
    CLOUD_HOSTS.include?(host)
  end

  def api_url
    cloud? ? "https://api.#{host}" : "https://#{host}/api"
  end

  def embed_host
    cloud? ? "cdn.#{host}" : host
  end

  def data_host
    host == 'docuseal.com' ? nil : embed_host
  end

  def script_url(name)
    "https://#{embed_host}/js/#{name}.js"
  end

  def form_url(submitter_slug)
    "https://#{host}/s/#{submitter_slug}"
  end

  def custom_css(name)
    Rails.root.join("app/assets/docuseal/#{name}.css").read
  end
end
