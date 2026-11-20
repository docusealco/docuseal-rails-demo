# frozen_string_literal: true

module Attendees
  module MarkOpened
    module_function

    def call(attendee, opened_at)
      attendee.update!(opened_at:) unless attendee.opened?

      attendee
    end
  end
end
