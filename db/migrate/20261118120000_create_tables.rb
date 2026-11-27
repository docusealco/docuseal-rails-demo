# frozen_string_literal: true

class CreateTables < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.string :name, null: false
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.timestamps
    end

    create_table :docuseal_templates do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :docuseal_id, null: false, index: { unique: true }
      t.string :slug, null: false, index: { unique: true }
      t.string :external_id, null: false, index: { unique: true }
      t.boolean :reusable, null: false, default: true
      t.text :roles, null: false, default: '[]'
      t.datetime :archived_at
      t.timestamps
    end

    create_table :docuseal_submissions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :docuseal_template, null: false, foreign_key: true
      t.integer :docuseal_id, null: false, index: { unique: true }
      t.datetime :completed_at
      t.datetime :expired_at
      t.timestamps
    end

    create_table :docuseal_submitters do |t|
      t.references :docuseal_submission, null: false, foreign_key: true
      t.integer :docuseal_id, null: false, index: { unique: true }
      t.string :slug, null: false, index: { unique: true }
      t.string :external_id, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :email
      t.string :role
      t.datetime :opened_at
      t.datetime :started_at
      t.datetime :declined_at
      t.datetime :completed_at
      t.timestamps
    end

    create_table :events do |t|
      t.references :account, null: false, foreign_key: true
      t.references :docuseal_template, foreign_key: true
      t.string :slug, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :kind, null: false
      t.date :starts_on, null: false
      t.text :description
      t.datetime :archived_at
      t.timestamps
    end

    create_table :attendees do |t|
      t.references :account, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true
      t.references :docuseal_submitter, null: false, foreign_key: true, index: { unique: true }
      t.string :name, null: false
      t.string :email, null: false
      t.timestamps
    end

    create_table :documents do |t|
      t.references :account, null: false, foreign_key: true
      t.references :docuseal_template, null: false, foreign_key: true
      t.references :docuseal_submission, foreign_key: true, index: { unique: true }
      t.references :attendee, foreign_key: true, index: { unique: true }
      t.datetime :archived_at
      t.timestamps
    end
  end
end
