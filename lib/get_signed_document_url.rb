# frozen_string_literal: true

module GetSignedDocumentUrl
  module_function

  def call(attendee)
    Docuseal.get_submission_documents(attendee.docuseal_submission_id, merge: true)['documents'].to_a.dig(0, 'url')
  end
end
