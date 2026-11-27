# frozen_string_literal: true

class Attendee < ApplicationRecord
  belongs_to :account
  belongs_to :event
  belongs_to :docuseal_submitter, optional: true
  has_one :docuseal_submission, through: :docuseal_submitter
  has_one :document, dependent: :delete

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email, presence: true, format: { with: EMAIL_FORMAT }
  validates :email, uniqueness: { scope: :event_id, message: 'is already registered for this event' }

  delegate :slug, :status, :completed?, :completed_at, to: :docuseal_submitter
end
