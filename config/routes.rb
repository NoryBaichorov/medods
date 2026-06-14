# frozen_string_literal: true

Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  get "up" => "rails/health#show", as: :rails_health_check #

  namespace :api do
    namespace :v1 do
      resources :tasks do
        resources :occurrences, only: %i[index update destroy], param: :date,
                                 constraints: { date: /\d{4}-\d{2}-\d{2}/ }
        resources :tags, only: %i[create destroy], controller: "task_tags"
      end

      resources :occurrences, only: %i[index]

      resources :tags, only: %i[index show create update destroy]
    end
  end
end
