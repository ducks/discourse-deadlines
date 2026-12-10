# frozen_string_literal: true

module DiscourseDeadlines
  class ClearDeadline
    include Service::Base

    params do
      attribute :topic_id, :integer

      validates :topic_id, presence: true
    end

    model :topic
    policy :can_set_decide_by
    model :deadline, optional: true
    only_if(:has_deadline) { step :destroy_deadline }

    private

    def fetch_topic(params:)
      Topic.find_by(id: params.topic_id)
    end

    def can_set_decide_by(guardian:, topic:)
      guardian.can_set_decide_by?(topic)
    end

    def fetch_deadline(topic:)
      Deadline.find_by(topic_id: topic.id)
    end

    def has_deadline(deadline:)
      deadline.present?
    end

    def destroy_deadline(deadline:)
      deadline.destroy!
    end
  end
end
