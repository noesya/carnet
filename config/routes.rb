Rails.application.routes.draw do
  resources :notes
  resources :cycles
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  authenticated :user do
    mount GoodJob::Engine => 'good_job'
  end

  resources :actions
  resources :users
  root to: "home#index"
end
