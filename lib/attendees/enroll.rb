# frozen_string_literal: true

module Attendees
  module Enroll
    module_function

    def call(event, attrs)
      attendee = event.attendees.new(attrs)
      enrolled = event.attendees.find_by(email: attendee.email)

      return enrolled if enrolled
      return attendee unless attendee.valid?

      submitter = create_submitter(event.template, attendee)

      attendee.update!(docuseal_submitter_id: submitter['id'], docuseal_submitter_slug: submitter['slug'])

      attendee
    end

    def create_submitter(template, attendee)
      submission = Docuseal.create_submission(
        template_id: template.docuseal_template_id,
        send_email: false,
        submitters: [{ name: attendee.name, email: attendee.email }]
      )

      submission['submitters'].first
    end
  end
end
