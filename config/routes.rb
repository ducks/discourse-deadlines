# frozen_string_literal: true

DiscourseDeadlines::Engine.routes.draw do
  put "/topics/:topic_id" => "topics#update"
  delete "/topics/:topic_id" => "topics#destroy"
  get "/admin/overdue" => "admin/overdue#index"
end

Discourse::Application.routes.draw do
  mount ::DiscourseDeadlines::Engine, at: "decide-by"

  # Serves the Ember app on a hard reload of the admin page, like core's
  # plugins/:plugin_id/settings route.
  get "/admin/plugins/:plugin_id/overdue" => "admin/plugins#show",
      :constraints => StaffConstraint.new,
      :plugin_id => /discourse-deadlines/
end
