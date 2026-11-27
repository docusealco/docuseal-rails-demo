# frozen_string_literal: true

class Document < ApplicationRecord
  belongs_to :account
  belongs_to :docuseal_template
  belongs_to :docuseal_submission, optional: true, dependent: :destroy
  belongs_to :attendee, optional: true

  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }
  scope :draft, -> { where(docuseal_submission_id: nil) }

  delegate :completed?, :expired?, :completed_at, to: :docuseal_submission, allow_nil: true

  def draft?
    docuseal_submission_id.nil?
  end

  def status
    draft? ? 'draft' : docuseal_submission.status
  end

  def docuseal_submitters
    draft? ? [] : docuseal_submission.docuseal_submitters
  end
end
