# frozen_string_literal: true

RSpec.describe "Setting a decide-by date in the composer" do
  fab!(:user) { Fabricate(:user, refresh_auto_groups: true) }
  fab!(:allowed_category, :category)
  fab!(:other_category, :category)

  let(:composer) { PageObjects::Components::Composer.new }
  let(:field) { PageObjects::Components::DiscourseDeadlinesComposerField.new }
  let(:banner) { PageObjects::Components::DiscourseDeadlinesBanner.new }
  let(:topic_page) { PageObjects::Pages::Topic.new }

  before do
    enable_current_plugin
    sign_in(user)
  end

  it "creates the topic with a decide-by date" do
    visit("/new-topic")
    composer.fill_title("Which database should we use")
    composer.fill_content("Postgres or something else, we need to decide.")
    field.fill_in_date(4.days.from_now.to_date)
    composer.create

    expect(topic_page).to have_topic_title("Which database should we use")
    expect(banner).to have_countdown("4 days left")
  end

  it "only offers the field in allowed categories" do
    SiteSetting.discourse_deadlines_allowed_categories = allowed_category.id.to_s
    visit("/new-topic")

    composer.switch_category(other_category.name)
    expect(field).to be_hidden

    composer.switch_category(allowed_category.name)
    expect(field).to be_visible
  end
end
