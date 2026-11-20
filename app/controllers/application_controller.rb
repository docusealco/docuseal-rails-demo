# frozen_string_literal: true

class ApplicationController < ActionController::Base
  before_action :authenticate_account!

  helper_method :current_account

  rescue_from Docuseal::Api::Error do |e|
    logger.error("DocuSeal request failed: #{e.message}")

    redirect_back_or_to root_path, alert: 'The document service did not respond as expected. Please try again.'
  end

  rescue_from ActionController::InvalidAuthenticityToken do
    redirect_back_or_to new_session_path, alert: 'This page was out of date. Please try again.'
  end

  rescue_from ActiveRecord::RecordNotFound do
    render 'not_found/show', status: :not_found
  end

  private

  def current_account
    @current_account ||= Account.find_by(id: session[:account_id]) if session[:account_id]
  end

  def authenticate_account!
    redirect_to new_session_path unless current_account
  end

  def sign_in(account)
    reset_session

    session[:account_id] = account.id
  end
end
