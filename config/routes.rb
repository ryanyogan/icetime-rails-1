Rails.application.routes.draw do
  # Authentication
  resource :session, only: [ :new, :create, :destroy ]
  resources :passwords, param: :token, only: [ :new, :create, :edit, :update ]
  
  # Registration
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  
  # Slots with nested bookings and messages
  resources :slots do
    resources :bookings, only: [:create, :destroy]
    resources :messages, only: [:create]
  end
  
  # Root
  root "slots#index"
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
