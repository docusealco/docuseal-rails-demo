# frozen_string_literal: true

class DocusealWebhooksController < ActionController::API
  COLUMNS = {
    'form.viewed' => :opened_at,
    'form.started' => :started_at,
    'form.declined' => :declined_at,
    'form.completed' => :completed_at
  }.freeze

  before_action :verify_secret!

  def create
    if params[:event_type] == 'submission.expired'
      expire_submission
    elsif COLUMNS.key?(params[:event_type])
      update_submitter(COLUMNS[params[:event_type]])
    end

    head :ok
  end

  private

  def expire_submission
    submission = DocusealSubmission.find_by(docuseal_id: params.dig(:data, :id))
    submission&.update!(expired_at: params.dig(:data, :expire_at) || Time.current)
  end

  def update_submitter(column)
    submitter = DocusealSubmitter.find_by(docuseal_id: params.dig(:data, :id))

    return unless submitter && submitter[column].nil?

    submitter.update!(column => params.dig(:data, column) || Time.current)

    submission = submitter.docuseal_submission
    submission.update!(completed_at: submitter.completed_at) if submission.docuseal_submitters.all?(&:completed?)
  end

  def verify_secret!
    secret = DocusealUtils::WEBHOOK_SECRET
    header = request.headers['X-Webhook-Secret'].to_s

    head :unauthorized if secret.blank? || !ActiveSupport::SecurityUtils.secure_compare(header, secret)
  end
end
