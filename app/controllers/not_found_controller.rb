# frozen_string_literal: true

class NotFoundController < ApplicationController
  skip_before_action :authenticate_account!
  skip_forgery_protection

  def show
    render status: :not_found
  end
end
