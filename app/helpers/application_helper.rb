# frozen_string_literal: true

module ApplicationHelper
  def svg_icon(icon_name, class: '')
    render(partial: "icons/#{icon_name}", locals: { class: })
  end
end
