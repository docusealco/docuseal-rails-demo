# frozen_string_literal: true

class AccountsController < ApplicationController
  skip_before_action :authenticate_account!

  def new
    @account = Account.new
  end

  def create
    @account = Account.new(params.require(:account).permit(:name, :email, :password))

    if @account.save
      sign_in(@account)

      redirect_to root_path, notice: "Welcome, #{@account.name}! Your account is ready."
    else
      render :new, status: :unprocessable_content
    end
  end
end
