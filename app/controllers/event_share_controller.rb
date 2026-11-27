# frozen_string_literal: true

class EventShareController < ApplicationController
  def show
    @event = current_account.events.active.find(params[:event_id])

    redirect_to event_documents_path(@event, setup: true) unless @event.docuseal_template
  end
end
