# frozen_string_literal: true

class AttendeeDocumentsController < ApplicationController
  def show
    attendee = Attendee.joins(:event).where(events: { account_id: current_account.id }).find(params[:attendee_id])
    url = Attendees.signed_document_url(attendee)

    if url
      redirect_to url, allow_other_host: true
    else
      redirect_to attendee.event, alert: 'The document is not signed yet.'
    end
  end
end
