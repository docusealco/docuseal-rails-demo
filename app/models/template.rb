# frozen_string_literal: true

class Template < ApplicationRecord
  belongs_to :account
  has_many :events, dependent: :nullify

  validates :name, presence: true
end
