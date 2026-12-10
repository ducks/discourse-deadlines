# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseDeadlinesComposerField < PageObjects::Components::Base
      SELECTOR = "#discourse-deadlines-composer-date"

      def fill_in_date(date)
        find(SELECTOR).fill_in(with: date)
        self
      end

      def visible?
        has_css?(SELECTOR)
      end

      def hidden?
        has_no_css?(SELECTOR)
      end
    end
  end
end
