# frozen_string_literal: true

module DiscourseDeadlines
  module Admin
    class OverdueController < ::Admin::AdminController
      requires_plugin PLUGIN_NAME

      def index
        DiscourseDeadlines::ListOverdue.call(service_params) do
          on_success do |deadlines:|
            render_serialized(
              deadlines || [],
              DiscourseDeadlines::OverdueTopicSerializer,
              root: "overdue_topics",
            )
          end
          on_failed_policy(:can_see_overdue_list) { raise Discourse::InvalidAccess }
        end
      end
    end
  end
end
