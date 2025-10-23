class HomeController < ApplicationController
  def index
    Rails.logger.info ">>> Home#index reached"
  end
end
