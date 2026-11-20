# frozen_string_literal: true

class EventShareController < ApplicationController
  def show
    @event = current_account.events.find(params[:event_id])

    return redirect_to event_documents_path(@event, setup: 1) unless @event.template
    return if Templates::CheckFields.call(@event.template)

    redirect_to event_fields_path(@event, setup: 1), alert: 'Add at least one field for attendees to fill in or sign.'
  end
end
