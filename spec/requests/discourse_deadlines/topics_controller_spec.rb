# frozen_string_literal: true

RSpec.describe DiscourseDeadlines::TopicsController do
  fab!(:user)
  fab!(:topic) { Fabricate(:topic, user:) }

  let(:decide_by_at) { 2.days.from_now.change(usec: 0) }

  before { enable_current_plugin }

  describe "#update" do
    it "requires login" do
      put "/decide-by/topics/#{topic.id}.json", params: { decide_by_at: decide_by_at.iso8601 }
      expect(response.status).to eq(403)
    end

    it "returns 404 when the plugin is disabled" do
      SiteSetting.discourse_deadlines_enabled = false
      sign_in(user)
      put "/decide-by/topics/#{topic.id}.json", params: { decide_by_at: decide_by_at.iso8601 }
      expect(response.status).to eq(404)
    end

    it "forbids users who are not the author or staff" do
      sign_in(Fabricate(:user))
      put "/decide-by/topics/#{topic.id}.json", params: { decide_by_at: decide_by_at.iso8601 }
      expect(response.status).to eq(403)
    end

    it "returns 404 for a missing topic" do
      sign_in(user)
      put "/decide-by/topics/-1.json", params: { decide_by_at: decide_by_at.iso8601 }
      expect(response.status).to eq(404)
    end

    it "rejects a date in the past" do
      sign_in(user)
      put "/decide-by/topics/#{topic.id}.json", params: { decide_by_at: 1.day.ago.iso8601 }
      expect(response.status).to eq(400)
      expect(response.parsed_body["errors"]).to be_present
    end

    it "sets the date" do
      sign_in(user)
      put "/decide-by/topics/#{topic.id}.json", params: { decide_by_at: decide_by_at.iso8601 }
      expect(response.status).to eq(200)
      expect(Time.zone.parse(response.parsed_body["decide_by_at"])).to eq_time(decide_by_at)
    end
  end

  describe "#destroy" do
    before { Fabricate(:discourse_deadlines_deadline, topic:) }

    it "requires login" do
      delete "/decide-by/topics/#{topic.id}.json"
      expect(response.status).to eq(403)
    end

    it "forbids users who are not the author or staff" do
      sign_in(Fabricate(:user))
      delete "/decide-by/topics/#{topic.id}.json"
      expect(response.status).to eq(403)
    end

    it "clears the date" do
      sign_in(user)
      delete "/decide-by/topics/#{topic.id}.json"
      expect(response.status).to eq(204)
      expect(DiscourseDeadlines::Deadline.exists?(topic_id: topic.id)).to eq(false)
    end
  end
end
