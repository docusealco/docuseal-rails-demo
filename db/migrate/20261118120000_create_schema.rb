# frozen_string_literal: true

class CreateSchema < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.string :name, null: false
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.timestamps
    end

    create_table :templates do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :docuseal_template_id, null: false
      t.timestamps
    end

    create_table :events do |t|
      t.references :account, null: false, foreign_key: true
      t.references :template, foreign_key: true
      t.string :slug, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :kind, null: false
      t.date :starts_on, null: false
      t.text :description
      t.timestamps
    end

    create_table :attendees do |t|
      t.references :event, null: false, foreign_key: true
      t.string :slug, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :email, null: false
      t.integer :docuseal_submission_id, null: false
      t.integer :docuseal_submitter_id, null: false, index: { unique: true }
      t.string :docuseal_submitter_slug, null: false, index: { unique: true }
      t.datetime :signed_at
      t.timestamps
      t.datetime :opened_at
      t.index %i[event_id email], unique: true
    end
  end
end
