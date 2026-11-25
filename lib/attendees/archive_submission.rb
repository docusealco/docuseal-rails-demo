# frozen_string_literal: true

module Attendees
  module ArchiveSubmission
    module_function

    def call(attendee)
      Docuseal.archive_submission(attendee.docuseal_submission_id)
    end
  end
end
