Rails.application.routes.draw do
  devise_for :users

  root "dashboard#index"

  resources :subjects
  resources :rooms
  resources :grades

  resources :exam_terms do
    member do
      patch :grade
      post :send_reminder
    end
    resources :term_registrations, only: [ :create ]
  end

  resources :term_registrations, only: [ :index, :destroy ]

  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  get "up" => "rails/health#show", as: :rails_health_check
end
