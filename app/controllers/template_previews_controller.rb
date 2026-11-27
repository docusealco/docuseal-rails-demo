# frozen_string_literal: true

class TemplatePreviewsController < ApplicationController
  def show
    @template = current_account.docuseal_templates.active.find(params[:template_id])
    @role = @template.roles.find { |role| role == params[:role] } || @template.roles.first
  end
end
