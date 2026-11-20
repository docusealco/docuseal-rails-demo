# frozen_string_literal: true

class Attendee < ApplicationRecord
  belongs_to :event

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email, presence: true, format: { with: /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/ }
  validates :email, uniqueness: { scope: :event_id, message: 'is already registered for this event' }

  def opened? = opened_at.present?

  def signed? = signed_at.present?
end
