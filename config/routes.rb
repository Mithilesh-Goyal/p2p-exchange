Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions" }
  devise_scope :user do
    get "users/otp", to: "users/otp_challenges#new", as: :new_otp_challenge
    post "users/otp", to: "users/otp_challenges#create", as: :otp_challenge
  end

  resource :two_factor, only: %i[show create destroy] do
    post :recovery_codes
  end

  resources :exchange_requests, path: "requests" do
    collection { get :mine }
    member { patch :cancel }
    resources :offers, only: :create
  end
  resources :offers, only: :index do
    resources :messages, only: %i[index create]
    member do
      patch :accept
      patch :decline
      patch :withdraw
      patch :complete
      patch :share_phone
      patch :unshare_phone
    end
  end

  resource :profile, only: %i[show edit update]

  namespace :admin do
    root "dashboard#show"
    resources :users, only: %i[index update]
  end

  get "locale/:locale", to: "locales#update", as: :locale, constraints: { locale: /en|hi/ }

  get "up" => "rails/health#show", as: :rails_health_check

  # Installable web app (PWA). The service worker route stays off: no offline caching of personal data.
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root "home#index"
end
