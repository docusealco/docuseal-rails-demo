# frozen_string_literal: true

class Attendee < ApplicationRecord
  belongs_to :event

  attribute :slug, :string, default: -> { SecureRandom.base58(14) }

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email, presence: true, format: { with: EMAIL_FORMAT }
  validates :email, uniqueness: { scope: :event_id, message: 'is already registered for this event' }

  def opened?
    opened_at.present?
  end

  def signed?
    signed_at.present?
  end
end
