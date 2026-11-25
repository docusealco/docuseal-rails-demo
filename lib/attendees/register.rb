# frozen_string_literal: true

module Attendees
  module Register
    module_function

    def call(event, attrs)
      attendee = event.attendees.new(attrs)

      return attendee unless attendee.valid?

      submission = create_submission(event.template, attendee)
      submitter = submission['submitters'].first

      attendee.update!(docuseal_submission_id: submission['id'], docuseal_submitter_id: submitter['id'],
                       docuseal_submitter_slug: submitter['slug'])

      attendee
    end

    def create_submission(template, attendee)
      Docuseal.create_submission(
        template_id: template.docuseal_template_id,
        send_email: false,
        submitters: [{ name: attendee.name, email: attendee.email, values: { 'Full Name' => attendee.name } }]
      )
    end
  end
end
