# frozen_string_literal: true

class Event < ApplicationRecord
  KINDS = { 'meeting' => 'Meeting', 'conference' => 'Conference', 'sport' => 'Sports event' }.freeze

  belongs_to :account
  belongs_to :docuseal_template, optional: true
  has_many :attendees, dependent: :destroy

  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }

  attribute :slug, :string, default: -> { SecureRandom.base58(14) }

  validates :name, :starts_on, presence: true
  validates :kind, inclusion: { in: KINDS.keys }
  validates :starts_on, comparison: { greater_than_or_equal_to: -> { Date.current }, message: "can't be in the past" },
                        if: :starts_on_changed?

  def kind_label
    KINDS[kind]
  end

  def registration_open?
    docuseal_template.present? && starts_on >= Date.current
  end
end
