# frozen_string_literal: true

class DocusealSubmission < ApplicationRecord
  STATUSES = %w[declined awaiting opened started completed].freeze

  belongs_to :account
  belongs_to :docuseal_template
  has_many :docuseal_submitters, dependent: :destroy

  def completed?
    completed_at.present?
  end

  def expired?
    expired_at.present? && !completed?
  end

  def status
    return 'expired' if expired?

    docuseal_submitters.map(&:status).min_by { |status| STATUSES.index(status) }
  end
end
