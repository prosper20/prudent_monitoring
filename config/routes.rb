Rails.application.routes.draw do
  get "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"

  namespace :prudent do
    get "/", to: "dashboard#index", as: :root
    resources :transactions, only: %i[index show new create] do
      resources :reports, only: %i[new create show] do
        patch :publish, on: :member
      end
      resources :recommendations, only: %i[create]
      resources :repayments, only: %i[create]
    end
  end

  # Investor/Investee are model names, so the portal controllers live in
  # non-colliding modules while keeping clean /investor and /investee URLs.
  namespace :investor, module: "investor_portal" do
    get "/", to: "dashboard#index", as: :root
    resources :transactions, only: %i[index show]
  end

  namespace :investee, module: "investee_portal" do
    get "/", to: "dashboard#index", as: :root
    resources :transactions, only: %i[index show]
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
end
