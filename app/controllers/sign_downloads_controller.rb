# frozen_string_literal: true

class SignDownloadsController < ApplicationController
  skip_before_action :authenticate_account!

  def show
    submitter = DocusealSubmitter.find_by!(slug: params[:sign_slug])

    render json: { url: DocusealUtils.signed_document_url(submitter.docuseal_submission) }
  end
end
