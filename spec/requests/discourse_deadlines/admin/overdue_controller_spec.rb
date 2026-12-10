# frozen_string_literal: true

RSpec.describe DiscourseDeadlines::Admin::OverdueController do
  fab!(:admin)
  fab!(:deadline, :discourse_deadlines_overdue_deadline)

  before { enable_current_plugin }

  describe "#index" do
    it "requires login" do
      get "/decide-by/admin/overdue.json"
      expect(response.status).to eq(403)
    end

    it "forbids moderators" do
      sign_in(Fabricate(:moderator))
      get "/decide-by/admin/overdue.json"
      expect(response.status).to eq(403)
    end

    it "returns 404 when the plugin is disabled" do
      SiteSetting.discourse_deadlines_enabled = false
      sign_in(admin)
      get "/decide-by/admin/overdue.json"
      expect(response.status).to eq(404)
    end

    it "lists overdue topics" do
      sign_in(admin)
      get "/decide-by/admin/overdue.json"
      expect(response.status).to eq(200)
      expect(response.parsed_body["overdue_topics"].map { _1["topic_id"] }).to eq(
        [deadline.topic_id],
      )
    end
  end
end
