# frozen_string_literal: true

class EventShareController < ApplicationController
  def show
    @event = current_account.events.find(params[:event_id])

    redirect_to event_documents_path(@event, setup: 1) unless @event.template
  end
end
