namespace :api, defaults: { format: :json } do
  namespace :v1 do
    resources :works, only: %i[index show] do
      get :cover, on: :member
      resources :chapters, only: %i[index show]
    end
  end
end
