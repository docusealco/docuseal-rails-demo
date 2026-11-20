# frozen_string_literal: true

class Event < ApplicationRecord
  KINDS = { 'meeting' => 'Meeting', 'conference' => 'Conference', 'sport' => 'Sports event' }.freeze

  belongs_to :account
  belongs_to :template, optional: true
  has_many :attendees, dependent: :destroy

  before_validation(on: :create) { self.slug ||= SecureRandom.alphanumeric(10).downcase }

  validates :name, :starts_on, presence: true
  validates :kind, inclusion: { in: KINDS.keys }
  validates :starts_on, comparison: { greater_than_or_equal_to: -> { Date.current }, message: "can't be in the past" },
                        if: :starts_on_changed?

  def kind_label = KINDS[kind]

  def registration_open? = template.present? && starts_on >= Date.current
end
