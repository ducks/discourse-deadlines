# frozen_string_literal: true

RSpec.describe DiscourseDeadlines::SetDeadline do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
    it { is_expected.to validate_presence_of(:decide_by_at) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:user)
    fab!(:topic) { Fabricate(:topic, user:) }

    let(:decide_by_at) { 3.days.from_now.change(usec: 0) }
    let(:params) { { topic_id: topic.id, decide_by_at: decide_by_at.iso8601 } }
    let(:dependencies) { { guardian: user.guardian } }

    before { enable_current_plugin }

    context "when the date is in the past" do
      let(:params) { { topic_id: topic.id, decide_by_at: 1.hour.ago.iso8601 } }

      it { is_expected.to fail_a_contract }
    end

    context "when the topic does not exist" do
      let(:params) { { topic_id: -1, decide_by_at: decide_by_at.iso8601 } }

      it { is_expected.to fail_to_find_a_model(:topic) }
    end

    context "when the user is not the author or staff" do
      let(:dependencies) { { guardian: Fabricate(:user).guardian } }

      it { is_expected.to fail_a_policy(:can_set_decide_by) }
    end

    context "when the category is not allowed" do
      before { SiteSetting.discourse_deadlines_allowed_categories = Fabricate(:category).id.to_s }

      it { is_expected.to fail_a_policy(:can_set_decide_by) }
    end

    context "when the author sets a date" do
      it { is_expected.to run_successfully }

      it "stores the deadline" do
        expect(result.deadline).to have_attributes(
          topic_id: topic.id,
          decide_by_at: decide_by_at,
          set_by_user_id: user.id,
          notified_at: nil,
        )
      end
    end

    context "when changing a date that was already handled" do
      fab!(:deadline) { Fabricate(:discourse_deadlines_deadline, topic:, notified_at: 1.hour.ago) }

      it "updates the date and re-arms the deadline" do
        expect { result }.not_to change { DiscourseDeadlines::Deadline.count }
        expect(deadline.reload).to have_attributes(decide_by_at:, notified_at: nil)
      end
    end

    context "when staff sets a date on someone else's topic" do
      let(:dependencies) { { guardian: Fabricate(:moderator).guardian } }

      it { is_expected.to run_successfully }
    end
  end
end
