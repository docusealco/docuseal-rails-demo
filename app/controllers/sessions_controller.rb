# frozen_string_literal: true

class SessionsController < ApplicationController
  skip_before_action :authenticate_account!, only: %i[new create]

  def new
    if current_account
      redirect_to root_path
    elsif Account.none?
      redirect_to new_account_path
    end
  end

  def create
    account = Account.authenticate_by(email: params[:email].to_s, password: params[:password].to_s)

    if account
      sign_in(account)

      redirect_to root_path
    else
      flash.now[:alert] = 'The email or password is incorrect.'

      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session

    redirect_to new_session_path
  end
end
