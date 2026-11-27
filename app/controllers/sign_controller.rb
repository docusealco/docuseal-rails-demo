# frozen_string_literal: true

class SignController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    @submitter = DocusealSubmitter.find_by!(slug: params[:slug])
    @submission = @submitter.docuseal_submission
    @event = @submitter.attendee&.event
  end
end
