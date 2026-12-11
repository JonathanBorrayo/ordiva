Rails.application.routes.draw do
  root "dashboard#index"
  devise_for :users
  resources :products
  resources :categories, except: %i[show new]
  resources :stock_movements, only: %i[index new create]
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
  resources :customers

  get "up" => "rails/health#show", as: :rails_health_check
end
