Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  namespace :api do
    namespace :v1 do
      post "auth/sign_in", to: "auth#sign_in"
      delete "auth/sign_out", to: "auth#sign_out"

      resources :users, only: [ :create ] do
        collection do
          get :account_status
          get :reports
        end
      end

      resources :books, only: [ :index, :show ] do
        collection do
          post :borrow_book
          post :return_book
          get :income
        end
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
