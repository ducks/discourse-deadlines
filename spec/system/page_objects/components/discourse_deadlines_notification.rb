# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseDeadlinesNotification < PageObjects::Components::Base
      def has_overdue_notification?(topic)
        has_css?(".notification .d-icon-hourglass-end") &&
          has_css?(".notification", text: topic.title)
      end
    end
  end
end
