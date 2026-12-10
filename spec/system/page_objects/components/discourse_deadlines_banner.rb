# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseDeadlinesBanner < PageObjects::Components::Base
      SELECTOR = ".discourse-deadlines-banner"

      def open_modal
        find("#{SELECTOR}__set, #{SELECTOR}__edit").click
        PageObjects::Modals::DiscourseDeadlines.new
      end

      def has_countdown?(text)
        has_css?("#{SELECTOR}__countdown", text:)
      end

      def has_overdue?
        has_css?("#{SELECTOR}--overdue #{SELECTOR}__countdown", text: "Overdue")
      end

      def has_set_button?
        has_css?("#{SELECTOR}__set")
      end

      def has_no_set_button?
        has_no_css?("#{SELECTOR}__set")
      end

      def has_edit_button?
        has_css?("#{SELECTOR}__edit")
      end

      def has_no_edit_button?
        has_no_css?("#{SELECTOR}__edit")
      end

      def has_no_date?
        has_no_css?("#{SELECTOR}__countdown")
      end
    end
  end
end
