# frozen_string_literal: true

module Events
  module Archive
    module_function

    def call(event)
      event.attendees.each { |attendee| Attendees::ArchiveSubmission.call(attendee) }

      event.destroy!
    end
  end
end
