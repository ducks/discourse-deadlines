# frozen_string_literal: true

module DiscourseDeadlines
  # Runs once per deadline: claims it, then records the small action and
  # notifies the author and watchers while the topic is still open.
  class HandleOverdue
    include Service::Base

    SMALL_ACTION_CODE = "decide_by_passed"
    NOTIFICATION_MESSAGE = "discourse_deadlines.notification.overdue"
    NOTIFICATION_TITLE = "discourse_deadlines.notification.title"

    params do
      attribute :deadline_id, :integer

      validates :deadline_id, presence: true
    end

    model :deadline
    model :topic
    step :claim_deadline
    only_if(:topic_open) do
      model :small_action, :add_small_action
      model :recipients, optional: true
      step :notify_recipients
    end

    private

    def fetch_deadline(params:)
      Deadline.due.find_by(id: params.deadline_id)
    end

    def fetch_topic(deadline:)
      Topic.find_by(id: deadline.topic_id)
    end

    def claim_deadline(deadline:)
      claimed =
        Deadline.where(id: deadline.id, notified_at: nil).update_all(notified_at: Time.zone.now)
      fail!("deadline already handled") if claimed == 0
    end

    def topic_open(topic:)
      !topic.closed? && !topic.archived?
    end

    def add_small_action(topic:)
      topic.add_small_action(Discourse.system_user, SMALL_ACTION_CODE, nil, skip_guardian: true)
    end

    def fetch_recipients(topic:)
      watcher_ids =
        TopicUser.where(
          topic_id: topic.id,
          notification_level: TopicUser.notification_levels[:watching],
        ).pluck(:user_id)

      User
        .real
        .activated
        .not_suspended
        .joins(:user_option)
        .where(id: [topic.user_id, *watcher_ids].uniq)
        .where(user_options: { discourse_deadlines_notify: true })
        .select { |user| user.guardian.can_see_topic?(topic) }
    end

    def notify_recipients(topic:, small_action:, recipients:)
      recipients.each do |user|
        Notification.create!(
          notification_type: Notification.types[:custom],
          user_id: user.id,
          topic_id: topic.id,
          post_number: small_action.post_number,
          data: {
            message: NOTIFICATION_MESSAGE,
            title: NOTIFICATION_TITLE,
            topic_title: topic.title,
            display_username: Discourse.system_user.username,
          }.to_json,
        )
      end
    end
  end
end
