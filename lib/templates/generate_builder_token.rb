# frozen_string_literal: true

module Templates
  module GenerateBuilderToken
    TTL = 1.hour

    module_function

    def call(account, template)
      payload = {
        user_email: ENV.fetch('DOCUSEAL_USER_EMAIL'),
        integration_email: account.email,
        template_id: template.docuseal_template_id,
        exp: TTL.from_now.to_i
      }

      JWT.encode(payload, ENV.fetch('DOCUSEAL_API_KEY'), 'HS256')
    end
  end
end
