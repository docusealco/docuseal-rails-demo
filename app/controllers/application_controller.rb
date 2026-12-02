# frozen_string_literal: true

class ApplicationController < ActionController::Base
  PER_PAGE = 10

  DEMO_REPOS = [['Node.js', 'docuseal-nodejs-demo'], ['Next.js', 'docuseal-nextjs-demo'], ['Rails', 'docuseal-rails-demo'],
                ['Python', 'docuseal-django-demo'], ['PHP', 'docuseal-laravel-demo'], ['Java', 'docuseal-java-demo'],
                ['.NET', 'docuseal-dotnet-demo'], ['Go', 'docuseal-go-demo']].freeze

  before_action :authenticate_account!

  helper_method :current_account

  helper do
    def svg_icon(icon_name, class: '')
      render(partial: "icons/#{icon_name}", locals: { class: })
    end

    def live_demo?
      ENV['LIVE'] == 'true'
    end

    def demo_repo_url(repo)
      "https://github.com/docusealco/#{repo}"
    end
  end

  rescue_from Docuseal::Api::Error do |e|
    logger.error("DocuSeal request failed: #{e.message}")

    redirect_back_or_to root_path, alert: 'We could not reach the document service. Please try again.'
  end

  rescue_from ActionController::InvalidAuthenticityToken do
    redirect_back_or_to new_session_path, alert: 'This page has expired. Please try again.'
  end

  rescue_from ActiveRecord::RecordNotFound do
    render 'not_found/show', status: :not_found
  end

  private

  def current_account
    @current_account ||= Account.find_by(id: session[:account_id]) if session[:account_id]
  end

  def paginate(scope)
    page = [params[:page].to_i, 1].max
    records = scope.offset((page - 1) * PER_PAGE).limit(PER_PAGE + 1).to_a

    [records.first(PER_PAGE), { page:, next: records.size > PER_PAGE }]
  end

  def authenticate_account!
    redirect_to new_session_path unless current_account
  end

  def sign_in(account)
    reset_session

    session[:account_id] = account.id
  end
end
