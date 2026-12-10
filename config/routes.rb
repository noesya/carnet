Rails.application.routes.draw do
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  authenticated :user do
    mount GoodJob::Engine => 'good_job'
  end
  resources :notes
  resources :cycles
  resources :actions do
    resources :notes, module: :actions
  end
  resources :users, except: [:new, :create] do
    member do
      post 'github_token'
    end
  end
  get ":year/:month/:day", 
      to: "days#show", 
      as: :day,
      constraints: {
        year: /\d{4}/,
        month: /\d{1,2}/,
        day: /\d{1,2}/
      }
  root to: "home#index"
end
