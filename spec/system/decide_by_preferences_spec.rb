# frozen_string_literal: true

RSpec.describe "Decide-by notification preference" do
  fab!(:user)

  let(:preferences_page) { PageObjects::Pages::UserPreferencesNotifications.new }
  let(:checkbox) { PageObjects::Components::DiscourseDeadlinesPreference.new }

  before do
    enable_current_plugin
    sign_in(user)
  end

  it "lets a user opt out" do
    preferences_page.visit(user)
    checkbox.toggle
    preferences_page.save_changes

    expect(checkbox).to be_unchecked
    page.refresh
    expect(checkbox).to be_unchecked
  end
end
