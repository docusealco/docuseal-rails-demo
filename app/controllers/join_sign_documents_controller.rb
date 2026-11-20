# frozen_string_literal: true

class JoinSignDocumentsController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    event = Event.find_by!(slug: params[:join_slug])
    attendee = event.attendees.find_by!(docuseal_submitter_slug: params[:sign_slug])
    url = Attendees.signed_document_url(attendee)

    if url
      redirect_to url, allow_other_host: true
    else
      redirect_to join_sign_path(event.slug, attendee.docuseal_submitter_slug)
    end
  end
end
