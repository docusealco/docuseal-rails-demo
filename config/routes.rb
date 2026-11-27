# frozen_string_literal: true

Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  root 'events#index'

  resource :session, only: %i[new create destroy]
  resources :accounts, only: %i[new create]

  resources :events, only: %i[index show new edit create update destroy] do
    resource :documents, only: %i[show update], controller: 'event_documents'
    resource :fields, only: %i[show], controller: 'event_fields'
    resource :share, only: %i[show], controller: 'event_share'
  end

  resources :templates, only: %i[index show new edit create update destroy] do
    resource :preview, only: %i[show], controller: 'template_previews'
  end

  resources :documents, only: %i[index show new edit create update destroy] do
    resource :download, only: %i[show], controller: 'document_downloads'
    resource :audit_log, only: %i[show], controller: 'document_audit_logs'
  end

  resources :join, only: %i[show update], param: :slug

  resources :sign, only: %i[show], param: :slug do
    resource :download, only: %i[show], controller: 'sign_downloads'
  end

  resources :docuseal_webhooks, only: %i[create]
end
