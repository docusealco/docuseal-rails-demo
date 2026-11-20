# frozen_string_literal: true

class EventFieldsController < ApplicationController
  def show
    @event = current_account.events.find(params[:event_id])

    return redirect_to event_documents_path(@event, setup: params[:setup]) unless @event.template

    @builder_token = Templates::GenerateBuilderToken.call(current_account, @event.template)
    @shared_with = @event.template.events.where.not(id: @event.id).order(:starts_on).pluck(:name)
  end
end
