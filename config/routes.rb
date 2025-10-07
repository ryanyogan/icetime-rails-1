Rails.application.routes.draw do
  get "notifications/index"
  get "notifications/mark_as_read"
  get "dashboard", to: "dashboard#index"
  post "dashboard/update_calendar", to: "dashboard#update_calendar"
  # Authentication
  resource :session, only: [ :new, :create, :destroy ]
  resources :passwords, param: :token, only: [ :new, :create, :edit, :update ]
  
  # Registration
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  
  # Slots with nested bookings and messages
  resources :slots do
    resources :bookings, only: [:create, :destroy] do
      member do
        patch :approve
        patch :reject
      end
    end
    resources :messages, only: [:create]
  end

  # Notifications
  resources :notifications, only: [:index] do
    member do
      patch :mark_as_read
    end
    collection do
      patch :mark_all_as_read
    end
  end
  
  # Root
  root "dashboard#index"
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
