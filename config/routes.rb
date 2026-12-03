Rails.application.routes.draw do
  # Slack slash-command webhooks
  resources :mod, only: [:create]
  resources :channels, only: [:create]

  resource :session, only: [:new, :create, :destroy]
  resource :magic_link, only: [:show, :create], path: "sign_in"

  namespace :admin do
    root to: redirect("/admin/settings")
    resource :settings, only: [:show, :update]
    resources :channels, except: [:show]
    resources :users, only: [:index, :create, :destroy]
  end

  root to: "application#index"
end
