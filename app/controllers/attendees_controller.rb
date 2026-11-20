# frozen_string_literal: true

class AttendeesController < ApplicationController
  def show
    @attendee = current_account.attendees.find(params[:id])

    return redirect_to @attendee.event, alert: 'The document is not signed yet.' unless @attendee.signed?

    @preview_token = Attendees::GeneratePreviewToken.call(@attendee)
  end
end
