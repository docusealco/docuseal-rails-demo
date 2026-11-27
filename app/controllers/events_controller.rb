# frozen_string_literal: true

class EventsController < ApplicationController
  before_action :load_event, only: %i[show edit update destroy]

  def index
    events = current_account.events
    @counts = { nil => events.active.count, 'true' => events.archived.count }
    events = (params[:archived] ? events.archived : events.active).includes(:docuseal_template).order(:starts_on)
    @events, @pagination = paginate(events)
    @registered_counts = current_account.attendees.group(:event_id).count
    @signed_counts = current_account.attendees.joins(:docuseal_submitter)
                                    .where.not(docuseal_submitters: { completed_at: nil }).group(:event_id).count
  end

  def show
    attendees = @event.attendees.includes(:docuseal_submitter, document: { docuseal_submission: :docuseal_submitters })
                      .order(created_at: :desc)
    @attendees, @pagination = paginate(attendees)
  end

  def new
    @event = current_account.events.new(kind: 'conference', starts_on: 1.month.from_now.to_date)
  end

  def edit; end

  def create
    @event = current_account.events.new(event_params)

    if @event.save
      redirect_to event_documents_path(@event, setup: true)
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @event.update(event_params)
      redirect_to @event, notice: 'The event has been updated.'
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @event.update!(archived_at: Time.current)

    redirect_to events_path, notice: 'The event has been archived.'
  end

  private

  def load_event
    events = current_account.events
    events = events.active unless action_name == 'show'

    @event = events.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:name, :kind, :starts_on, :description)
  end
end
