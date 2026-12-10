# frozen_string_literal: true

module DiscourseDeadlines
  class ListOverdue
    include Service::Base

    LIMIT = 200

    policy :can_see_overdue_list
    model :deadlines, optional: true

    private

    def can_see_overdue_list(guardian:)
      guardian.can_see_decide_by_overdue_list?
    end

    def fetch_deadlines
      Deadline
        .joins(:topic)
        .includes(topic: %i[user category])
        .where("discourse_deadlines.decide_by_at < ?", Time.zone.now)
        .where(
          topics: {
            closed: false,
            archived: false,
            deleted_at: nil,
            archetype: Archetype.default,
          },
        )
        .order(:decide_by_at)
        .limit(LIMIT)
        .to_a
    end
  end
end
