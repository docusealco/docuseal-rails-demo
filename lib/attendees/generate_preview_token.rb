# frozen_string_literal: true

module Attendees
  module GeneratePreviewToken
    TTL = 1.hour

    module_function

    def call(attendee)
      payload = { slug: attendee.docuseal_submitter_slug, preview: true, exp: TTL.from_now.to_i }

      JWT.encode(payload, ENV.fetch('DOCUSEAL_API_KEY'), 'HS256')
    end
  end
end
