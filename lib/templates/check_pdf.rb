# frozen_string_literal: true

module Templates
  module CheckPdf
    SIGNATURE = '%PDF-'

    module_function

    def call(file)
      header = file.read(SIGNATURE.size)
      file.rewind

      header == SIGNATURE
    end
  end
end
