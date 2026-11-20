# frozen_string_literal: true

class EventFieldsController < ApplicationController
  def show
    @event = current_account.events.find(params[:event_id])

    return redirect_to event_documents_path(@event) unless @event.template

    @builder_token = Templates::GenerateBuilderToken.call(current_account, @event.template)
  end
end
