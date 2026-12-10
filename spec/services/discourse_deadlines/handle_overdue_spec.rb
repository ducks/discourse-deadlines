# frozen_string_literal: true

RSpec.describe DiscourseDeadlines::HandleOverdue do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:deadline_id) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:) }

    fab!(:author, :user)
    fab!(:watcher, :user)
    fab!(:regular_user, :user)
    fab!(:topic) { Fabricate(:topic, user: author) }
    fab!(:deadline) { Fabricate(:discourse_deadlines_overdue_deadline, topic:) }

    let(:params) { { deadline_id: deadline.id } }

    before do
      enable_current_plugin
      TopicUser.change(
        watcher.id,
        topic.id,
        notification_level: TopicUser.notification_levels[:watching],
      )
      TopicUser.change(
        regular_user.id,
        topic.id,
        notification_level: TopicUser.notification_levels[:tracking],
      )
    end

    def decide_by_notifications
      Notification.where(topic:, notification_type: Notification.types[:custom])
    end

    context "when the deadline is not due" do
      before { deadline.update!(decide_by_at: 1.day.from_now) }

      it { is_expected.to fail_to_find_a_model(:deadline) }
    end

    context "when the deadline was already handled" do
      before { deadline.update!(notified_at: 1.minute.ago) }

      it { is_expected.to fail_to_find_a_model(:deadline) }
    end

    context "when the topic was deleted" do
      before { topic.trash! }

      it { is_expected.to fail_to_find_a_model(:topic) }
    end

    context "when the topic is closed" do
      before { topic.update!(closed: true) }

      it { is_expected.to run_successfully }

      it "marks the deadline handled without notifying" do
        expect { result }.not_to change { decide_by_notifications.count }
        expect(deadline.reload.notified_at).to be_present
      end
    end

    context "when the deadline is due" do
      it { is_expected.to run_successfully }

      it "adds a small action post" do
        result
        expect(topic.posts.last).to have_attributes(
          post_type: Post.types[:small_action],
          action_code: "decide_by_passed",
        )
      end

      it "notifies the author and watchers" do
        result
        expect(decide_by_notifications.pluck(:user_id)).to contain_exactly(author.id, watcher.id)
      end

      it "stores the notification message" do
        result
        expect(decide_by_notifications.first.data_hash).to include(
          message: "discourse_deadlines.notification.overdue",
          topic_title: topic.title,
        )
      end

      it "skips users who opted out" do
        watcher.user_option.update!(discourse_deadlines_notify: false)
        result
        expect(decide_by_notifications.pluck(:user_id)).to contain_exactly(author.id)
      end

      it "only runs once" do
        result
        expect { described_class.call(params:) }.not_to change { Post.count }
      end
    end
  end
end
