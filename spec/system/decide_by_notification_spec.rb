# frozen_string_literal: true

RSpec.describe "Decide-by overdue notification" do
  fab!(:author, :user)
  fab!(:topic) { Fabricate(:topic, user: author) }
  fab!(:post) { Fabricate(:post, topic:, user: author) }

  let(:notification) { PageObjects::Components::DiscourseDeadlinesNotification.new }

  before do
    enable_current_plugin
    Fabricate(:discourse_deadlines_overdue_deadline, topic:)
    Jobs::DiscourseDeadlines::NotifyOverdue.new.execute({})
    sign_in(author)
  end

  it "shows the notification to the author" do
    visit("/u/#{author.username}/notifications")

    expect(notification).to have_overdue_notification(topic)
  end
end
