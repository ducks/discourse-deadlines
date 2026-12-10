# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseDeadlinesSmallAction < PageObjects::Components::Base
      def has_passed_notice?
        has_css?(".small-action .small-action-desc", text: "Decide-by date passed")
      end
    end
  end
end
