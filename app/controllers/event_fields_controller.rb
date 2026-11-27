# frozen_string_literal: true

class EventFieldsController < ApplicationController
  def show
    @event = current_account.events.active.find(params[:event_id])

    return redirect_to event_documents_path(@event, setup: params[:setup]) unless @event.docuseal_template

    @builder_token = DocusealUtils.builder_token(current_account, @event.docuseal_template)
    @shared_with = @event.docuseal_template.events.active.where.not(id: @event.id).order(:starts_on).pluck(:name)
  end
end
