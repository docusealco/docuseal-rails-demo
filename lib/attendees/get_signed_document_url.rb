# frozen_string_literal: true

module Attendees
  module GetSignedDocumentUrl
    module_function

    def call(attendee)
      return unless attendee.signed?

      Docuseal.get_submission_documents(attendee.docuseal_submission_id, merge: true)['documents'].to_a.dig(0, 'url')
    end
  end
end
