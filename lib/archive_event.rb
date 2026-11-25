# frozen_string_literal: true

module ArchiveEvent
  module_function

  def call(event)
    event.attendees.each { |attendee| Docuseal.archive_submission(attendee.docuseal_submission_id) }

    event.destroy!
  end
end
