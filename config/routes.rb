Rails.application.routes.draw do
  resource :session, only: [ :new, :create, :destroy ]
  resources :passwords, param: :token, only: [ :new, :create, :edit, :update ]

  resources :slots

  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"

  root "slots#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
