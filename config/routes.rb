Rails.application.routes.draw do
  resource :session, only: %i[new create destroy]
  resource :registration, only: %i[new create edit update destroy]
  resources :passwords, only: %i[new create edit update], param: :token

  resources :products, only: %i[index show]

  resource :locale, only: :update
  resource :privacy, only: :show

  resource :cart, only: :show
  resources :cart_items, only: %i[create update destroy]
  resources :orders, only: %i[index show new create] do
    patch :cancel, on: :member
  end

  namespace :admin do
    root "products#index"
    resources :products, except: :show
    resources :product_categories, except: :show
    resources :orders, only: %i[index show update]
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "products#index"
end
