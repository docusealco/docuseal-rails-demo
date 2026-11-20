# frozen_string_literal: true

module Attendees
  module MarkSigned
    module_function

    def call(attendee, signed_at)
      attendee.update!(signed_at:) unless attendee.signed?

      attendee
    end
  end
end
