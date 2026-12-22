Rails.application.routes.draw do
  # Health check endpoint for Docker / Kubernetes probes
  get "up" => "rails/health#show", as: :rails_health_check

  # Serve uploaded product images stored in storage/uploads
  get "uploads/:filename", to: "uploads#show", constraints: { filename: /[^\/]+/ }

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"

      # Authentication
      post "login",  to: "auth#login"
      post "signup", to: "auth#signup"
      get  "me",     to: "auth#me"

      # Public Catalog
      resources :categories, only: [ :index, :show ]
      resources :products,   only: [ :index, :show ]

      # Cart (works for guests via X-Cart-Id and authenticated users via Bearer token)
      resource :cart, only: [ :show ] do
        post :merge
      end
      resources :cart_items, only: [ :create, :update, :destroy ]

      # Checkout & Orders
      post "checkout", to: "orders#checkout"
      resources :orders, only: [ :index, :show ]

      # Account Profile
      resource :user, only: [ :show, :update, :destroy ], path: "profile"

      # Contact Form
      post "contact", to: "contacts#create"

      # Admin API
      namespace :admin do
        get "dashboard", to: "dashboard#index"
        resources :products
        resources :categories
        resources :orders, only: [ :index, :show, :update ]
      end
    end
  end
end
