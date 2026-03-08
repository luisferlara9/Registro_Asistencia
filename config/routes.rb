Rails.application.routes.draw do
  get "settings/index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Sidekiq web interface
  require 'sidekiq/web'
  mount Sidekiq::Web => '/sidekiq'

  resources :students
  resources :courses do
    get 'enroll_students', on: :member
    post 'enroll', on: :member
    delete 'unenroll/:student_id', on: :member, to: 'courses#unenroll', as: :unenroll
  end
  resources :attendances do
    get 'students/:course_id', on: :collection, action: :students, as: :students
  end
  resources :reports, only: [:index] do
    get 'course', on: :collection, action: :course_report, as: :course
    get 'student', on: :collection, action: :student_report, as: :student
  end
  resources :settings, only: [:index]

  root "dashboard#index"

  # Defines the root path route ("/")
  # root "posts#index"
end
