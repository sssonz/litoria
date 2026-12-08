Rails.application.routes.draw do
  draw :vk_catalog
  resource :invitation, only: [ :show, :create ]
  get "members/login", to: "member_sessions#new", as: :member_login
  post "members/login", to: "member_sessions#create"
  namespace :admin do
    root "dashboard#index"
    resources :invitations, only: [ :index, :create ]

    resources :works, only: [ :index ]

    resources :rubrics, only: [
      :index, :new, :create, :edit, :update, :destroy
    ]
  end

  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  get "about", to: "pages#about", as: :about
  get "coming-soon", to: "pages#coming_soon", as: :coming_soon

  root "home#index"

  resources :subscribers, only: [ :create ]

  resources :works, only: [
    :index, :show, :new, :create, :edit, :update, :destroy
  ] do
    delete :remove_cover, on: :member

    resources :comments, only: [ :create ]

    resources :chapters, only: [
      :show, :new, :create, :edit, :update, :destroy
    ] do
      resource :poll, controller: "chapter_polls", only: [ :new, :create ] do
        patch :close
        post :vote
      end

      # Комментарии к главе
      resources :comments, only: [ :create ]
    end
  end

  resources :comments, only: [ :edit, :update, :destroy ]

  resources :users, only: [ :show ]
  resources :tags, only: [ :index, :show ]
  resources :fandoms, only: [ :index, :show ]

  get "up" => "rails/health#show", as: :rails_health_check
end
