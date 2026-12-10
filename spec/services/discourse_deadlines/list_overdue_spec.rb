# frozen_string_literal: true

RSpec.describe DiscourseDeadlines::ListOverdue do
  describe ".call" do
    subject(:result) { described_class.call(guardian:) }

    fab!(:admin)
    fab!(:older) { Fabricate(:discourse_deadlines_deadline, decide_by_at: 5.days.ago) }
    fab!(:newer) { Fabricate(:discourse_deadlines_deadline, decide_by_at: 1.day.ago) }
    fab!(:future) { Fabricate(:discourse_deadlines_deadline, decide_by_at: 1.day.from_now) }
    fab!(:closed) do
      Fabricate(
        :discourse_deadlines_deadline,
        topic: Fabricate(:topic, closed: true),
        decide_by_at: 2.days.ago,
      )
    end

    let(:guardian) { admin.guardian }

    before { enable_current_plugin }

    context "when the user is not an admin" do
      let(:guardian) { Fabricate(:moderator).guardian }

      it { is_expected.to fail_a_policy(:can_see_overdue_list) }
    end

    context "when the user is an admin" do
      it { is_expected.to run_successfully }

      it "lists open overdue topics, oldest first" do
        expect(result.deadlines).to eq([older, newer])
      end
    end
  end
end
