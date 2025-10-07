Rails.application.routes.draw do
  resource :session, only: [ :new, :create, :destroy ]
  resources :passwords, param: :token, only: [ :new, :create, :edit, :update ]

  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"

  root "sessions#new"

  get "up" => "rails/health#show", as: :rails_health_check
end
