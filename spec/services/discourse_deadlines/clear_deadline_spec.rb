# frozen_string_literal: true

RSpec.describe DiscourseDeadlines::ClearDeadline do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:user)
    fab!(:topic) { Fabricate(:topic, user:) }

    let(:params) { { topic_id: topic.id } }
    let(:dependencies) { { guardian: user.guardian } }

    before { enable_current_plugin }

    context "when the topic does not exist" do
      let(:params) { { topic_id: -1 } }

      it { is_expected.to fail_to_find_a_model(:topic) }
    end

    context "when the user cannot set the date" do
      let(:dependencies) { { guardian: Fabricate(:user).guardian } }

      it { is_expected.to fail_a_policy(:can_set_decide_by) }
    end

    context "when there is no deadline" do
      it { is_expected.to run_successfully }
    end

    context "when there is a deadline" do
      before { Fabricate(:discourse_deadlines_deadline, topic:) }

      it "removes it" do
        expect { result }.to change { DiscourseDeadlines::Deadline.count }.by(-1)
      end
    end
  end
end
