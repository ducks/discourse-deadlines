# frozen_string_literal: true

RSpec.describe Jobs::DiscourseDeadlines::NotifyOverdue do
  fab!(:deadline, :discourse_deadlines_overdue_deadline)
  fab!(:future_deadline, :discourse_deadlines_deadline)

  before { enable_current_plugin }

  def small_actions
    Post.where(action_code: "decide_by_passed")
  end

  it "does nothing when the plugin is disabled" do
    SiteSetting.discourse_deadlines_enabled = false
    expect { described_class.new.execute({}) }.not_to change { small_actions.count }
  end

  it "handles due deadlines once" do
    expect { 2.times { described_class.new.execute({}) } }.to change { small_actions.count }.by(1)
    expect(small_actions.last.topic_id).to eq(deadline.topic_id)
    expect(future_deadline.reload.notified_at).to be_nil
  end
end
