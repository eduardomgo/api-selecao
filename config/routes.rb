Rails.application.routes.draw do
  namespace :provider do
    resources :topup, only: [:create]
  end
end
