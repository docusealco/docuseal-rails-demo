# frozen_string_literal: true

module DocusealUtils
  API_KEY = ENV.fetch('DOCUSEAL_API_KEY', nil)
  USER_EMAIL = ENV.fetch('DOCUSEAL_USER_EMAIL', nil)
  WEBHOOK_SECRET = ENV.fetch('DOCUSEAL_WEBHOOK_SECRET', nil).presence
  WEBHOOK_HMAC_SECRET = ENV.fetch('DOCUSEAL_WEBHOOK_HMAC_SECRET', nil).presence
  WEBHOOK_SIGNATURE_TOLERANCE = 5.minutes
  IS_CONFIGURED = API_KEY.present? && USER_EMAIL.present?

  HOST = ENV.fetch('DOCUSEAL_HOST', 'docuseal.com')
  IS_CLOUD = %w[docuseal.com docuseal.eu].include?(HOST)
  API_URL = IS_CLOUD ? "https://api.#{HOST}" : "https://#{HOST}/api"
  EMBED_HOST = IS_CLOUD ? "cdn.#{HOST}" : HOST
  BUILDER_SCRIPT_URL = "https://#{EMBED_HOST}/js/builder.js".freeze
  FORM_SCRIPT_URL = "https://#{EMBED_HOST}/js/form.js".freeze
  FORM_URL = "https://#{HOST}/s".freeze
  TEMPLATE_FORM_URL = "https://#{HOST}/d".freeze
  BUILDER_CSS = Rails.root.join('app/assets/docuseal/builder.css').read.freeze
  FORM_CSS = Rails.root.join('app/assets/docuseal/form.css').read.freeze

  TOKEN_TTL = 5.hours
  EXPIRES_IN = 1.month

  module_function

  def builder_token(account, docuseal_template)
    payload = {
      user_email: USER_EMAIL,
      integration_email: account.email,
      template_id: docuseal_template.docuseal_id,
      exp: TOKEN_TTL.from_now.to_i
    }

    JWT.encode(payload, API_KEY, 'HS256')
  end

  def form_token(docuseal_submitter)
    payload = { slug: docuseal_submitter.slug, preview: true, exp: TOKEN_TTL.from_now.to_i }

    JWT.encode(payload, API_KEY, 'HS256')
  end

  def template_form_token(docuseal_template, role:)
    payload = { slug: docuseal_template.slug, role:, dry_run: true, exp: TOKEN_TTL.from_now.to_i }

    JWT.encode(payload, API_KEY, 'HS256')
  end

  def valid_webhook_signature?(header, body)
    timestamp, signature = header.to_s.split('.', 2)
    timestamp = Integer(timestamp, exception: false)

    return false unless timestamp && signature
    return false if (Time.current.to_i - timestamp).abs > WEBHOOK_SIGNATURE_TOLERANCE

    expected = OpenSSL::HMAC.hexdigest('SHA256', WEBHOOK_HMAC_SECRET, "#{timestamp}.#{body}")

    ActiveSupport::SecurityUtils.secure_compare(expected, signature)
  end

  def signed_document_url(docuseal_submission)
    Docuseal.get_submission_documents(docuseal_submission.docuseal_id, merge: true)['documents'].to_a.dig(0, 'url')
  end

  def audit_log_url(docuseal_submission)
    Docuseal.get_submission(docuseal_submission.docuseal_id)['audit_log_url']
  end

  def template_roles(docuseal_template)
    Docuseal.get_template(docuseal_template.docuseal_id)['submitters'].pluck('name')
  end

  def create_template_from_files(account, files, name: nil, reusable: true)
    docuseal_template = account.docuseal_templates.new(
      name: name.presence || File.basename(files.first.original_filename, '.*'), reusable:
    )

    template = Docuseal.create_template_from_pdf(
      name: docuseal_template.name,
      folder_name: account.name,
      external_id: docuseal_template.external_id,
      shared_link: false,
      documents: files.map { |file| { name: file.original_filename, file: Base64.strict_encode64(file.read) } }
    )

    docuseal_template.update!(docuseal_id: template['id'], slug: template['slug'],
                              roles: template['submitters'].pluck('name'))

    docuseal_template
  end

  def archive_template(docuseal_template)
    Docuseal.archive_template(docuseal_template.docuseal_id)

    docuseal_template.events.each { |event| event.update!(docuseal_template: nil) }
    docuseal_template.update!(archived_at: Time.current)
  end

  def archive_submission(docuseal_submission)
    Docuseal.archive_submission(docuseal_submission.docuseal_id)
  end

  def create_submission(docuseal_template, submitters, send_email: false, message: nil)
    docuseal_submission = docuseal_template.docuseal_submissions.new(account: docuseal_template.account)
    submitters = submitters.map do |attrs|
      docuseal_submitter = docuseal_submission.docuseal_submitters.build(attrs.slice(:name, :email, :role))

      attrs.merge(external_id: docuseal_submitter.external_id)
    end

    submission = Docuseal.create_submission(
      **{ template_id: docuseal_template.docuseal_id, send_email:, message:, submitters:,
          expire_at: EXPIRES_IN.from_now.utc.to_s }.compact
    )

    docuseal_submission.docuseal_id = submission['id']
    docuseal_submission.docuseal_submitters.each do |docuseal_submitter|
      submitter = submission['submitters'].find { |item| item['external_id'] == docuseal_submitter.external_id }

      docuseal_submitter.assign_attributes(docuseal_id: submitter['id'], slug: submitter['slug'])
    end
    docuseal_submission.save!

    docuseal_submission
  end
end
