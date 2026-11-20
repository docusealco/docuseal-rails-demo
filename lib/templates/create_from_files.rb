# frozen_string_literal: true

module Templates
  module CreateFromFiles
    module_function

    def call(account, files, name: nil)
      name = name.presence || File.basename(files.first.original_filename, '.*')

      docuseal_template = Docuseal.create_template_from_pdf(
        name:,
        folder_name: account.name,
        documents: files.map { |file| { name: file.original_filename, file: Base64.strict_encode64(file.read) } }
      )

      account.templates.create!(name:, docuseal_template_id: docuseal_template['id'])
    end
  end
end
