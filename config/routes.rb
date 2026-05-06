Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resource :session, only: [ :create ]
      resource :balance, only: [ :show ]
      resource :deposit, only: [ :create ]
      resource :transfers, only: [ :create ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
