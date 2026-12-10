# frozen_string_literal: true

module PageObjects
  module Pages
    class DiscourseDeadlinesAdminOverdue < PageObjects::Pages::Base
      def visit
        page.visit("/admin/plugins/discourse-deadlines/overdue")
        self
      end

      def topic_ids
        all(".discourse-deadlines-overdue__row").map { _1["data-topic-id"].to_i }
      end

      def has_topics_in_order?(topics)
        has_css?(".discourse-deadlines-overdue__row", count: topics.size) &&
          topic_ids == topics.map(&:id)
      end

      def has_empty_state?
        has_css?(".admin-config-area-empty-list")
      end
    end
  end
end
