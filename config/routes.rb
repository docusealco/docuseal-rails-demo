# frozen_string_literal: true

Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  root 'events#index'

  resource :session, only: %i[new create destroy]
  resources :accounts, only: %i[new create]

  resources :events do
    resource :documents, only: %i[show update], controller: 'event_documents'
    resource :fields, only: %i[show], controller: 'event_fields'
    resource :share, only: %i[show], controller: 'event_share'
  end

  resources :attendees, only: %i[show] do
    resource :document, only: %i[show], controller: 'attendee_documents'
  end

  resources :join, only: %i[show update], param: :slug do
    resources :sign, only: %i[show], param: :slug, controller: 'join_sign' do
      resource :document, only: %i[show], controller: 'join_sign_documents'
    end
  end

  resources :docuseal_webhooks, only: %i[create]

  match '*path', to: 'not_found#show', via: :all
end
