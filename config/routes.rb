Rails.application.routes.draw do
  root "dashboard#index"
  devise_for :users
  resources :products
  resources :categories, except: %i[show new]

  get "up" => "rails/health#show", as: :rails_health_check
end
