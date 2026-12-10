# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseDeadlinesListBadge < PageObjects::Components::Base
      def has_badge?(topic, text:)
        has_css?(
          ".topic-list-item[data-topic-id='#{topic.id}'] .discourse-deadlines-list-badge",
          text:,
        )
      end
    end
  end
end
