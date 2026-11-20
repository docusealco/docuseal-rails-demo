# frozen_string_literal: true

class JoinController < ApplicationController
  skip_before_action :authenticate_account!
  before_action :load_event

  def show
    @attendee = @event.attendees.new
  end

  def update
    return redirect_to join_path(@event.slug) unless @event.enrollment_open?

    @attendee = Attendees::Enroll.call(@event, params.require(:attendee).permit(:name, :email))

    if @attendee.persisted?
      redirect_to join_sign_path(@event.slug, @attendee.docuseal_submitter_slug)
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def load_event
    @event = Event.find_by!(slug: params[:slug])
  end
end
