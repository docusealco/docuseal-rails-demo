# frozen_string_literal: true

class SignController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    @attendee = Attendee.find_by!(slug: params[:slug])
    @event = @attendee.event
  end
end
