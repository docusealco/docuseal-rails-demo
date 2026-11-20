# frozen_string_literal: true

module Templates
  module CheckFields
    module_function

    def call(template)
      Docuseal.get_template(template.docuseal_template_id)['fields'].to_a.any?
    end
  end
end
