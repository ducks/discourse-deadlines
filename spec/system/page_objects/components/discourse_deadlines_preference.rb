# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseDeadlinesPreference < PageObjects::Components::Base
      SELECTOR = ".pref-discourse-deadlines-notify input[type='checkbox']"

      def toggle
        find(SELECTOR).click
        self
      end

      def checked?
        has_css?("#{SELECTOR}:checked")
      end

      def unchecked?
        has_css?("#{SELECTOR}:not(:checked)")
      end
    end
  end
end
