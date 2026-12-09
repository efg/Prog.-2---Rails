Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Partial-page (Turbo frame) update for the "server time" widget on the
  # welcome page: the browser fetches only this frame's content, no full
  # page reload.
  get "time", to: "welcome#time", as: :server_time

  # Root path
  root "welcome#index"
end
