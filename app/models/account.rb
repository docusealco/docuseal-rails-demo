# frozen_string_literal: true

class Account < ApplicationRecord
  DEMO_PASSWORD = 'password'
  DEMO_ACCOUNTS = [
    { name: 'Northside Tech Meetups', email: 'northside@example.com' },
    { name: 'Lakeshore Running Club', email: 'lakeshore@example.com' },
    { name: 'Summit Events Co', email: 'summit@example.com' }
  ].freeze

  has_secure_password

  has_many :events, dependent: :destroy
  has_many :attendees, dependent: :destroy
  has_many :documents, dependent: :destroy
  has_many :docuseal_submissions, dependent: :destroy
  has_many :docuseal_templates, dependent: :destroy

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: EMAIL_FORMAT }
  validates :password, length: { minimum: 6 }, allow_nil: true
end
