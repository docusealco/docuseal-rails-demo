# frozen_string_literal: true

class JoinSignController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    @event = Event.find_by!(slug: params[:join_slug])
    @attendee = Attendees::RefreshSigned.call(@event.attendees.find_by!(docuseal_submitter_slug: params[:slug]))
  end
end
