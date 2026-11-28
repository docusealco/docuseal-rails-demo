# frozen_string_literal: true

class TemplatePreviewsController < ApplicationController
  def show
    @template = current_account.docuseal_templates.active.find(params[:template_id])
    @role = @template.roles.find { |role| role == params[:role] } || @template.roles.first
    @form_token = DocusealUtils.template_form_token(@template, role: @role)
  end
end
