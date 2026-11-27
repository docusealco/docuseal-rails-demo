# frozen_string_literal: true

class DocumentsController < ApplicationController
  def index
    documents = current_account.documents
    active = documents.active
    @counts = { nil => active.count, 'attendees' => active.where.not(attendee_id: nil).count,
                'sent' => active.where(attendee_id: nil).count, 'archived' => documents.archived.count }

    documents = case params[:tab]
                when 'archived' then documents.archived
                when 'attendees' then active.where.not(attendee_id: nil)
                when 'sent' then active.where(attendee_id: nil)
                else active
                end

    documents = documents.includes(:docuseal_template, attendee: :event, docuseal_submission: :docuseal_submitters)
                         .order(created_at: :desc)
    @documents, @pagination = paginate(documents)
  end

  def show
    @document = current_account.documents.find(params[:id])

    return redirect_to edit_document_path(@document) if @document.draft?

    @form_token = DocusealUtils.form_token(@document.docuseal_submitters.first)
  end

  def new
    templates = current_account.docuseal_templates.active.reusable.order(created_at: :desc)
    @templates, @pagination = paginate(templates)
    @template = current_account.docuseal_templates.active.find_by(id: params[:template_id])
    return unless @template

    @roles = @template.roles.presence || DocusealUtils.template_roles(@template)
    @message = default_message
  end

  def edit
    @document = current_account.documents.active.draft.find(params[:id])
    @template = @document.docuseal_template

    if params[:step] == 'signers'
      @roles = @template.roles.presence || DocusealUtils.template_roles(@template)
      @message = default_message
    else
      @builder_token = DocusealUtils.builder_token(current_account, @template)
    end
  end

  def create
    files = Array(params[:files]).select { |file| file.respond_to?(:read) }

    if files.any?
      template = DocusealUtils.create_template_from_files(current_account, files, reusable: false)

      redirect_to edit_document_path(current_account.documents.create!(docuseal_template: template))
    else
      template = current_account.docuseal_templates.active.find(params[:template_id])

      send_document(current_account.documents.new(docuseal_template: template))
    end
  end

  def update
    document = current_account.documents.active.draft.find(params[:id])

    send_document(document)
  rescue Docuseal::Api::Error => e
    raise unless e.message.include?('does not contain fields')

    redirect_to edit_document_path(document), alert: 'Please add at least one field before inviting signers.'
  end

  def destroy
    document = current_account.documents.active.find(params[:id])

    DocusealUtils.archive_submission(document.docuseal_submission) unless document.draft?
    document.update!(archived_at: Time.current)

    redirect_to documents_path, notice: 'The document has been archived.'
  end

  private

  def send_document(document)
    submitters = params.require(:submitters).values.map do |submitter|
      submitter.permit(:name, :email, :role).to_h.symbolize_keys.compact_blank
    end

    if submitters.any? { |submitter| submitter[:name].blank? }
      return redirect_back_or_to(documents_path, alert: 'Please enter a name for every signer.')
    end

    message = params.fetch(:message, {}).permit(:subject, :body).to_h.symbolize_keys.compact_blank
    send_email = params[:send_email] == 'true'

    document.update!(
      docuseal_submission: DocusealUtils.create_submission(document.docuseal_template, submitters,
                                                           send_email:, message: message.presence)
    )

    notice = if send_email
               'The document has been sent to its signers.'
             else
               'The document has been created. Copy the signing links to share it.'
             end

    redirect_to(documents_path, notice:)
  end

  def default_message
    {
      subject: "Please sign #{@template.name}",
      body: <<~TEXT
        Hi there,

        #{current_account.name} invites you to sign "#{@template.name}".

        [Review and sign]({{submitter.link}})

        Please reply to this email if you did not expect this.

        Thanks,
        #{current_account.name}
      TEXT
    }
  end
end
