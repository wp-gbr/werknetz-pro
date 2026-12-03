# frozen_string_literal: true

WerknetzPro::Engine.routes.draw do
  get "/sync" => "sync#show"
  put "/sync" => "sync#update"
  post "/vertrag" => "vertrag#create"
end

Discourse::Application.routes.draw { mount ::WerknetzPro::Engine, at: "/werknetz-pro" }
