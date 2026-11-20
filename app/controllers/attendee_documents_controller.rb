# frozen_string_literal: true

class AttendeeDocumentsController < ApplicationController
  def show
    attendee = Attendee.joins(:event).where(events: { account_id: current_account.id }).find(params[:attendee_id])
    render json: [Attendees::GetSignedDocumentUrl.call(attendee)].compact
  end
end
