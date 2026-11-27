# frozen_string_literal: true

class DocusealTemplate < ApplicationRecord
  belongs_to :account
  has_many :docuseal_submissions, dependent: :restrict_with_exception
  has_many :documents, dependent: :restrict_with_exception
  has_many :events, dependent: :nullify

  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }
  scope :reusable, -> { where(reusable: true) }

  serialize :roles, coder: JSON

  attribute :external_id, :string, default: -> { SecureRandom.base58(14) }

  validates :name, presence: true
end
