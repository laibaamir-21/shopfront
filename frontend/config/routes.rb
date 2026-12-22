Rails.application.routes.draw do
  # Health check endpoint for Docker / Kubernetes probes
  get "up" => "rails/health#show", as: :rails_health_check
  get "health" => "health#show"

  # Proxies product images & admin uploads from the Backend API tier
  get "media/products/:filename", to: "media#product_image", constraints: { filename: /[^\/]+/ }
  get "media/uploads/:filename",  to: "media#upload_image",  constraints: { filename: /[^\/]+/ }

  # Exact same user-facing routes & navigation as the original monolith
  resources :categories, only: [ :index, :show ]
  resources :products,   only: [ :index, :show ]

  root "pages#home"

  get  "about",   to: "pages#about"
  get  "contact", to: "pages#contact"
  post "contact", to: "pages#create_contact"

  resources :users, only: [ :new, :create, :show, :edit, :update, :destroy ]
  get    "login",  to: "sessions#new"
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :cart_items, only: [ :create, :update, :destroy ]
  resource  :cart,       only: [ :show ]

  get  "checkout", to: "checkouts#new"
  post "checkout", to: "checkouts#create"

  resources :orders, only: [ :index, :show ]

  namespace :admin do
    root to: "dashboard#index"
    resources :products
    resources :categories
    resources :orders, only: [ :index, :show, :update ]
  end
end
