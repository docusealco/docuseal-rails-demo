# frozen_string_literal: true

module Templates
  module_function

  def pdf?(file)
    header = file.read(5)
    file.rewind

    header == '%PDF-'
  end

  def fields?(template)
    Docuseal.get_template(template.docuseal_template_id)['fields'].to_a.any?
  end
end
