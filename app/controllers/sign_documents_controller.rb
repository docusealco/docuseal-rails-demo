# frozen_string_literal: true

class SignDocumentsController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    attendee = Attendee.find_by!(slug: params[:sign_slug])

    render json: { url: GetSignedDocumentUrl.call(attendee) }
  end
end
