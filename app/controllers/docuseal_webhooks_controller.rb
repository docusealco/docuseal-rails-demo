# frozen_string_literal: true

class DocusealWebhooksController < ApplicationController
  skip_before_action :authenticate_account!
  skip_forgery_protection

  before_action :verify_secret

  def create
    attendee = Attendee.find_by(docuseal_submitter_id: params.dig(:data, :id))

    case attendee && params[:event_type]
    when 'form.viewed'
      attendee.update!(opened_at: params.dig(:data, :opened_at) || Time.current) unless attendee.opened?
    when 'form.completed'
      attendee.update!(signed_at: params.dig(:data, :completed_at)) unless attendee.signed?
    end

    head :ok
  end

  private

  def verify_secret
    secret = ENV.fetch('DOCUSEAL_WEBHOOK_SECRET', '')
    header = request.headers['X-Webhook-Secret'].to_s

    head :unauthorized if secret.blank? || !ActiveSupport::SecurityUtils.secure_compare(header, secret)
  end
end
