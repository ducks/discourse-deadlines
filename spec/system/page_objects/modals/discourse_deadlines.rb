# frozen_string_literal: true

module PageObjects
  module Modals
    class DiscourseDeadlines < PageObjects::Modals::Base
      MODAL_SELECTOR = ".discourse-deadlines-modal"

      def form
        PageObjects::Components::FormKit.new("#{MODAL_SELECTOR} .form-kit")
      end

      def fill_in_date(date)
        form.field("date").fill_in(date)
        self
      end

      def save
        find("#{MODAL_SELECTOR}__save").click
      end

      def clear
        find("#{MODAL_SELECTOR}__clear").click
      end
    end
  end
end
