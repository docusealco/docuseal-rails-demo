# frozen_string_literal: true

class JoinController < ApplicationController
  skip_before_action :authenticate_account!
  before_action :load_event

  def show
    @attendee = @event.attendees.new
  end

  def update
    return redirect_to join_path(@event.slug) unless @fields_added && @event.registration_open?

    @attendee = Attendees::Register.call(@event, attendee_params)

    if @attendee.persisted?
      (session[:registrations] ||= {})[@event.id.to_s] = @attendee.docuseal_submitter_slug

      redirect_to join_sign_path(@event.slug, @attendee.docuseal_submitter_slug)
    else
      render :show, status: :unprocessable_content
    end
  rescue Docuseal::Api::Error
    @attendee = @event.attendees.new(attendee_params)
    @attendee.errors.add(:base, 'Registration is not available right now. Please contact the organizer.')

    render :show, status: :unprocessable_content
  end

  private

  def load_event
    @event = Event.find_by!(slug: params[:slug])
    @fields_added = @event.template.present? && Templates::CheckFields.call(@event.template)
    @registered = @event.attendees.find_by(docuseal_submitter_slug: session.dig(:registrations, @event.id.to_s))
  end

  def attendee_params
    params.require(:attendee).permit(:name, :email)
  end
end
