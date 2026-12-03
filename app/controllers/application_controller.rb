class ApplicationController < ActionController::Base
  include Authentication

  def index
    render inline: "<p>Are you looking for <a href='https://jmkoni.github.io/slack-pairs/'>the docs</a>?</p>" \
      "<p>Admins can <a href='<%= new_session_path %>'>sign in</a> to change settings.</p>"
  end
end
