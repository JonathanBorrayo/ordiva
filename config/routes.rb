Rails.application.routes.draw do
  root "dashboard#index"
  devise_for :users
  resources :products
  resources :categories, except: %i[show new]
  resources :stock_movements, only: %i[index new create]
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
  resources :customers
  resource :monthly_goal, only: :update
  resources :reports, only: :index, path: "reportes" do
    collection do
      get :sales, path: "ventas"
      get :inventory, path: "inventario"
    end
  end
  resources :sales, only: %i[index show new create] do
    patch :cancel, on: :member
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
