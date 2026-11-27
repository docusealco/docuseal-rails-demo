# frozen_string_literal: true

class DocumentDownloadsController < ApplicationController
  def show
    document = current_account.documents.find(params[:document_id])

    render json: { url: DocusealUtils.signed_document_url(document.docuseal_submission) }
  end
end
