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
    submitters = Array.wrap(params.dig(:data, :submitters)).grep(ActionController::Parameters)
    external_ids = submitters.filter_map { |item| item[:external_id].presence }

    submission = DocusealSubmitter.find_by(external_id: external_ids)&.docuseal_submission

    return unless submission && submission.docuseal_id.to_s == params.dig(:data, :id).to_s

    submission.update!(expired_at: params.dig(:data, :expire_at) || Time.current)
  end

  def update_submitter(column)
    external_id = params.dig(:data, :external_id).presence

    return unless external_id

    submitter = DocusealSubmitter.find_by(external_id:, docuseal_id: params.dig(:data, :id))

    return unless submitter && submitter[column].nil?

    submitter.update!(column => params.dig(:data, column) || Time.current)

    submission = submitter.docuseal_submission
    submission.update!(completed_at: submitter.completed_at) if submission.docuseal_submitters.all?(&:completed?)
  end

  def verify_secret!
    secret = DocusealUtils::WEBHOOK_SECRET
    hmac_secret = DocusealUtils::WEBHOOK_HMAC_SECRET

    if secret && !ActiveSupport::SecurityUtils.secure_compare(request.headers['X-Webhook-Secret'].to_s, secret)
      return head :unauthorized
    end

    return unless hmac_secret

    head :unauthorized unless DocusealUtils.valid_webhook_signature?(request.headers['X-Docuseal-Signature'],
                                                                     request.raw_post)
  end
end
