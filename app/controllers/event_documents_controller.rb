# frozen_string_literal: true

class EventDocumentsController < ApplicationController
  before_action :load_event

  def show
    templates = current_account.docuseal_templates.active.reusable.order(created_at: :desc)
    @templates, @pagination = paginate(templates)
  end

  def update
    files = Array(params[:files]).select { |file| file.respond_to?(:read) }

    if files.any?
      attach_uploaded_files(files)
    elsif params[:template_id].present?
      attach_existing_template
    else
      redirect_to documents_path, alert: 'Please upload a PDF or choose one of your templates.'
    end
  end

  private

  def attach_uploaded_files(files)
    @event.update!(docuseal_template: DocusealUtils.create_template_from_files(current_account, files,
                                                                               name: params[:name]))

    redirect_to event_fields_path(@event, setup: params[:setup])
  end

  def attach_existing_template
    @event.update!(docuseal_template: current_account.docuseal_templates.active.reusable.find(params[:template_id]))

    redirect_to params[:setup] ? event_share_path(@event) : @event
  end

  def documents_path
    event_documents_path(@event, setup: params[:setup])
  end

  def load_event
    @event = current_account.events.active.find(params[:event_id])
  end
end
