# frozen_string_literal: true

module Attendees
  module ArchiveSubmission
    module_function

    def call(attendee)
      submitter = Docuseal.get_submitter(attendee.docuseal_submitter_id)

      Docuseal.archive_submission(submitter['submission_id'])
    end
  end
end
