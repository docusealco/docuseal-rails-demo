# frozen_string_literal: true

class AttendeesController < ApplicationController
  def show
    @attendee = Attendee.joins(:event).where(events: { account_id: current_account.id }).find(params[:id])

    return redirect_to @attendee.event, alert: 'The document is not signed yet.' unless @attendee.signed?

    @preview_token = Attendees::GeneratePreviewToken.call(@attendee)
  end
end
