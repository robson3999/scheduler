Rails.application.routes.draw do
  resources :schedules
  resources :users

  root "schedules#index"
end
