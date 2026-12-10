# frozen_string_literal: true

module Jobs
  module DiscourseDeadlines
    class NotifyOverdue < ::Jobs::Scheduled
      every 5.minutes

      BATCH_SIZE = 100

      def execute(_args)
        return if !SiteSetting.discourse_deadlines_enabled

        ::DiscourseDeadlines::Deadline
          .due
          .order(:decide_by_at)
          .limit(BATCH_SIZE)
          .pluck(:id)
          .each { |deadline_id| ::DiscourseDeadlines::HandleOverdue.call(params: { deadline_id: }) }
      end
    end
  end
end
