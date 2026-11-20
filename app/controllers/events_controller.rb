# frozen_string_literal: true

class EventsController < ApplicationController
  before_action :load_event, only: %i[show edit update destroy]

  def index
    @events = current_account.events.includes(:template).order(:starts_on)
    @registered_counts = Attendee.where(event: @events).group(:event_id).count
    @signed_counts = Attendee.where(event: @events).where.not(signed_at: nil).group(:event_id).count
  end

  def show
    @attendees = @event.attendees.order(created_at: :desc)
    @fields_added = @event.template.present? && Templates::CheckFields.call(@event.template)
  end

  def new
    @event = current_account.events.new(kind: 'conference', starts_on: 1.month.from_now.to_date)
  end

  def edit; end

  def create
    @event = current_account.events.new(event_params)

    if @event.save
      redirect_to event_documents_path(@event, setup: 1)
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @event.update(event_params)
      redirect_to @event, notice: 'Event updated.'
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    Events::Archive.call(@event)

    redirect_to events_path, notice: 'Event deleted.'
  end

  private

  def load_event
    @event = current_account.events.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:name, :kind, :starts_on, :description)
  end
end
