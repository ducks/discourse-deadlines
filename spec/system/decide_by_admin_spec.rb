# frozen_string_literal: true

RSpec.describe "Admin list of overdue topics" do
  fab!(:admin)
  fab!(:older) { Fabricate(:discourse_deadlines_deadline, decide_by_at: 4.days.ago) }
  fab!(:newer) { Fabricate(:discourse_deadlines_deadline, decide_by_at: 1.hour.ago) }
  fab!(:upcoming, :discourse_deadlines_deadline)

  let(:overdue_page) { PageObjects::Pages::DiscourseDeadlinesAdminOverdue.new }

  before do
    enable_current_plugin
    sign_in(admin)
  end

  it "lists open overdue topics, oldest first" do
    overdue_page.visit

    expect(overdue_page).to have_topics_in_order([older.topic, newer.topic])
  end

  it "shows an empty state" do
    DiscourseDeadlines::Deadline.where(id: [older.id, newer.id]).delete_all
    overdue_page.visit

    expect(overdue_page).to have_empty_state
  end
end
