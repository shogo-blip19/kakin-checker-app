Rails.application.routes.draw do
  root "top#index"

  resources :users, only: %i[new create]

  resources :pays, only: %i[index new create edit update destroy]

  resources :archives, only: :index

  resource :budget, only: %i[new create edit update destroy]

  resource :account, only: %i[edit update]

  resource :preset_titles, only: %i[edit update]

  resource :mypage, only: :show

  resources :password_resets, only: %i[ new create edit update ], param: :token

  get "up" => "rails/health#show", as: :rails_health_check

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  get "home", to: "home#index"


  get "terms", to: "pages#terms"

  get "privacy", to: "pages#privacy"

  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end
end
