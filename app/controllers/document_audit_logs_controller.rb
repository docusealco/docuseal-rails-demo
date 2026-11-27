# frozen_string_literal: true

class DocumentAuditLogsController < ApplicationController
  def show
    document = current_account.documents.find(params[:document_id])

    render json: { url: DocusealUtils.audit_log_url(document.docuseal_submission) }
  end
end
