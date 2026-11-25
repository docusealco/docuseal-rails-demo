# frozen_string_literal: true

module DocusealIntegration
  CLOUD_HOSTS = %w[docuseal.com docuseal.eu].freeze

  module_function

  def configured? = ENV['DOCUSEAL_API_KEY'].present? && ENV['DOCUSEAL_USER_EMAIL'].present?

  def host = ENV.fetch('DOCUSEAL_HOST', 'docuseal.com')

  def cloud? = CLOUD_HOSTS.include?(host)

  def api_url = cloud? ? "https://api.#{host}" : "https://#{host}/api"

  def embed_host = cloud? ? "cdn.#{host}" : host

  def data_host = host == 'docuseal.com' ? nil : embed_host

  def script_url(name) = "https://#{embed_host}/js/#{name}.js"

  def form_url(submitter_slug) = "https://#{host}/s/#{submitter_slug}"

  def custom_css(name) = Rails.root.join("app/assets/docuseal/#{name}.css").read
end
