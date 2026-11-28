# frozen_string_literal: true

class JoinController < ApplicationController
  skip_before_action :authenticate_account!
  before_action :load_event

  def show
    @attendee = @event.attendees.new
  end

  def update
    return redirect_to join_path(@event.slug) unless @event.registration_open?

    @attendee = @event.attendees.new(attendee_params.merge(account: @event.account))

    return render :show, status: :unprocessable_content unless @attendee.valid?

    docuseal_submission = DocusealUtils.create_submission(
      @event.docuseal_template,
      [{ name: @attendee.name, email: @attendee.email, values: { 'Full Name' => @attendee.name },
         metadata: { event_id: @event.id } }]
    )

    @attendee.update!(docuseal_submitter: docuseal_submission.docuseal_submitters.first)
    @event.account.documents.create!(docuseal_template: @event.docuseal_template, docuseal_submission:,
                                     attendee: @attendee)

    (session[:registrations] ||= {})[@event.id.to_s] = @attendee.slug

    redirect_to sign_path(@attendee.slug)
  rescue Docuseal::Api::Error
    @attendee.errors.add(:base, 'Registration is unavailable right now. Please contact the organizer.')

    render :show, status: :unprocessable_content
  end

  private

  def load_event
    @event = Event.active.find_by!(slug: params[:slug])
    @registered = @event.attendees.joins(:docuseal_submitter)
                        .find_by(docuseal_submitters: { slug: session.dig(:registrations, @event.id.to_s) })
  end

  def attendee_params
    params.require(:attendee).permit(:name, :email)
  end
end
