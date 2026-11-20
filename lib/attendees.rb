# frozen_string_literal: true

module Attendees
  module_function

  def mark_signed(attendee, signed_at)
    attendee.update!(signed_at:) unless attendee.signed?

    attendee
  end

  def archive_submission(attendee)
    submitter = Docuseal.get_submitter(attendee.docuseal_submitter_id)

    Docuseal.archive_submission(submitter['submission_id'])
  end

  def signed_document_url(attendee)
    submitter = Docuseal.get_submitter(attendee.docuseal_submitter_id)

    return if submitter['status'] != 'completed'

    Docuseal.get_submission_documents(submitter['submission_id'], merge: true)['documents'].to_a.dig(0, 'url')
  end
end
