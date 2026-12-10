# frozen_string_literal: true

module DiscourseDeadlines
  class SetDeadline
    include Service::Base

    params do
      attribute :topic_id, :integer
      attribute :decide_by_at, :datetime

      validates :topic_id, presence: true
      validates :decide_by_at, presence: true
      validate :decide_by_at_in_future, if: -> { decide_by_at.present? }

      def decide_by_at_in_future
        if decide_by_at <= Time.zone.now
          errors.add(:decide_by_at, I18n.t("discourse_deadlines.errors.must_be_in_future"))
        end
      end
    end

    model :topic
    policy :can_set_decide_by
    transaction { model :deadline, :upsert_deadline }

    private

    def fetch_topic(params:)
      Topic.find_by(id: params.topic_id)
    end

    def can_set_decide_by(guardian:, topic:)
      guardian.can_set_decide_by?(topic)
    end

    def upsert_deadline(params:, topic:, guardian:)
      deadline = Deadline.find_or_initialize_by(topic_id: topic.id)
      if deadline.new_record? || deadline.decide_by_at != params.decide_by_at
        deadline.decide_by_at = params.decide_by_at
        deadline.set_by_user_id = guardian.user.id
        deadline.notified_at = nil
        deadline.save!
      end
      deadline
    end
  end
end
