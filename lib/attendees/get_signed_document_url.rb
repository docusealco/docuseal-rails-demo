# frozen_string_literal: true

module Attendees
  module GetSignedDocumentUrl
    module_function

    def call(attendee)
      submitter = Docuseal.get_submitter(attendee.docuseal_submitter_id)

      return if submitter['status'] != 'completed'

      Docuseal.get_submission_documents(submitter['submission_id'], merge: true)['documents'].to_a.dig(0, 'url')
    end
  end
end
