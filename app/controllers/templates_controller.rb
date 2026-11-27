# frozen_string_literal: true

class TemplatesController < ApplicationController
  def index
    templates = current_account.docuseal_templates.reusable
    @counts = { nil => templates.active.count, 'true' => templates.archived.count }
    templates = (params[:archived] ? templates.archived : templates.active).order(created_at: :desc)
    @templates, @pagination = paginate(templates)
  end

  def show
    @template = current_account.docuseal_templates.active.find(params[:id])
    @builder_token = DocusealUtils.builder_token(current_account, @template)
  end

  def new; end

  def edit
    @template = current_account.docuseal_templates.active.find(params[:id])
    @builder_token = DocusealUtils.builder_token(current_account, @template)
  end

  def create
    files = Array(params[:files]).select { |file| file.respond_to?(:read) }

    return redirect_to new_template_path, alert: 'Please upload at least one PDF.' if files.empty?

    template = DocusealUtils.create_template_from_files(current_account, files, name: params[:name])

    redirect_to edit_template_path(template)
  end

  def update
    template = current_account.docuseal_templates.active.find(params[:id])
    template.update!(name: params[:name].presence || template.name, roles: Array(params[:roles]).map(&:to_s))

    head :no_content
  end

  def destroy
    DocusealUtils.archive_template(current_account.docuseal_templates.active.find(params[:id]))

    redirect_to templates_path, notice: 'The template has been archived.'
  end
end
