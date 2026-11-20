# frozen_string_literal: true

class EventDocumentsController < ApplicationController
  before_action :load_event

  def show
    @templates = current_account.templates.order(created_at: :desc)
  end

  def update
    files = Array(params[:files]).select { |file| file.respond_to?(:read) }

    if files.any? && !files.all? { |file| Templates.pdf?(file) }
      redirect_to event_documents_path(@event), alert: 'Only PDF files can be uploaded.'
    elsif files.any?
      @event.update!(template: Templates::CreateFromFiles.call(current_account, files, name: params[:name]))

      redirect_to event_fields_path(@event)
    elsif params[:template_id].present?
      @event.update!(template: current_account.templates.find(params[:template_id]))

      redirect_to event_share_path(@event)
    else
      redirect_to event_documents_path(@event), alert: 'Upload a PDF or choose one of your templates.'
    end
  end

  private

  def load_event
    @event = current_account.events.find(params[:event_id])
  end
end
