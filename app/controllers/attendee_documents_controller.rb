# frozen_string_literal: true

class AttendeeDocumentsController < ApplicationController
  def show
    attendee = current_account.attendees.find(params[:attendee_id])
    render json: { url: Attendees::GetSignedDocumentUrl.call(attendee) }
  end
end
