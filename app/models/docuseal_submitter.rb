# frozen_string_literal: true

class DocusealSubmitter < ApplicationRecord
  belongs_to :docuseal_submission
  has_one :attendee, dependent: :restrict_with_exception

  attribute :external_id, :string, default: -> { SecureRandom.base58(14) }

  def completed?
    completed_at.present?
  end

  def status
    if completed_at
      'completed'
    elsif declined_at
      'declined'
    elsif started_at
      'started'
    elsif opened_at
      'opened'
    else
      'awaiting'
    end
  end
end
