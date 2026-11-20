# frozen_string_literal: true

class JoinSignDocumentsController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    event = Event.find_by!(slug: params[:join_slug])
    attendee = event.attendees.find_by!(docuseal_submitter_slug: params[:sign_slug])

    render json: { url: Attendees::GetSignedDocumentUrl.call(attendee) }
  end
end
