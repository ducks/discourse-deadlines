# frozen_string_literal: true

RSpec.describe "Decide-by badge in topic lists" do
  fab!(:user)
  fab!(:upcoming) { Fabricate(:post).topic }
  fab!(:overdue) { Fabricate(:post).topic }

  let(:badge) { PageObjects::Components::DiscourseDeadlinesListBadge.new }

  before do
    enable_current_plugin
    Fabricate(:discourse_deadlines_deadline, topic: upcoming, decide_by_at: 5.hours.from_now)
    Fabricate(:discourse_deadlines_overdue_deadline, topic: overdue)
    sign_in(user)
  end

  it "shows a compact countdown or overdue marker" do
    visit("/latest")

    expect(badge).to have_badge(upcoming, text: "4h")
    expect(badge).to have_badge(overdue, text: "Overdue")
  end
end
