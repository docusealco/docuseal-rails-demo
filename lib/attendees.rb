# frozen_string_literal: true

module Attendees
  module_function

  def mark_signed(attendee, signed_at)
    attendee.update!(signed_at:) unless attendee.signed?

    attendee
  end

  def signed_document_url(attendee)
    Docuseal.get_submitter(attendee.docuseal_submitter_id)['documents'].to_a.dig(0, 'url')
  end
end
