# frozen_string_literal: true

module Events
  module Archive
    module_function

    def call(event)
      event.attendees.each { |attendee| Attendees.archive_submission(attendee) }

      event.destroy!
    end
  end
end
