module Admin
  # Admin pages: signed-in users only.
  class BaseController < ApplicationController
    before_action :require_sign_in
  end
end
