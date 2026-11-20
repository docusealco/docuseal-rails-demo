# frozen_string_literal: true

module Attendees
  module RefreshSigned
    module_function

    def call(attendee)
      return attendee if attendee.signed?

      submitter = Docuseal.get_submitter(attendee.docuseal_submitter_id)

      return attendee if submitter['status'] != 'completed'

      Attendees::MarkSigned.call(attendee, submitter['completed_at'])
    end
  end
end
