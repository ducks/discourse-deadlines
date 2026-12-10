# frozen_string_literal: true

RSpec.describe "Decide-by date on a topic" do
  fab!(:author) { Fabricate(:user, refresh_auto_groups: true) }
  fab!(:other_user, :user)
  fab!(:topic) { Fabricate(:topic, user: author) }
  fab!(:post) { Fabricate(:post, topic:, user: author) }

  let(:topic_page) { PageObjects::Pages::Topic.new }
  let(:banner) { PageObjects::Components::DiscourseDeadlinesBanner.new }
  let(:small_action) { PageObjects::Components::DiscourseDeadlinesSmallAction.new }

  before { enable_current_plugin }

  it "lets the author set and clear the date" do
    sign_in(author)
    topic_page.visit_topic(topic)

    banner.open_modal.fill_in_date(3.days.from_now.to_date).save
    expect(banner).to have_countdown("3 days left")

    banner.open_modal.clear
    expect(banner).to have_no_date
    expect(banner).to have_set_button
  end

  it "shows the date without controls to other users" do
    Fabricate(:discourse_deadlines_deadline, topic:, decide_by_at: 50.hours.from_now)
    sign_in(other_user)
    topic_page.visit_topic(topic)

    expect(banner).to have_countdown("2 days left")
    expect(banner).to have_no_edit_button
  end

  it "marks a passed date as overdue" do
    Fabricate(:discourse_deadlines_overdue_deadline, topic:)
    sign_in(other_user)
    topic_page.visit_topic(topic)

    expect(banner).to have_overdue
  end

  it "shows nothing when the plugin is disabled" do
    Fabricate(:discourse_deadlines_deadline, topic:)
    SiteSetting.discourse_deadlines_enabled = false
    sign_in(author)
    topic_page.visit_topic(topic)

    expect(topic_page).to have_topic_title(topic.title)
    expect(banner).to have_no_date
    expect(banner).to have_no_set_button
  end

  it "records the passed deadline in the topic" do
    deadline = Fabricate(:discourse_deadlines_overdue_deadline, topic:)
    DiscourseDeadlines::HandleOverdue.call(params: { deadline_id: deadline.id })
    sign_in(other_user)
    topic_page.visit_topic(topic)

    expect(small_action).to have_passed_notice
  end
end
