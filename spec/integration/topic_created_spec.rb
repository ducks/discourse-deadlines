# frozen_string_literal: true

RSpec.describe PostCreator do
  fab!(:user) { Fabricate(:user, refresh_auto_groups: true) }

  let(:decide_by_at) { 4.days.from_now.change(usec: 0) }

  before { enable_current_plugin }

  def create_topic(**opts)
    PostCreator.create!(
      user,
      title: "We need to pick a database",
      raw: "Postgres or something else? Let us decide.",
      **opts,
    )
  end

  it "stores the decide-by date sent with a new topic" do
    post = create_topic(decide_by_at: decide_by_at.iso8601)
    expect(post.topic.reload.decide_by_deadline.decide_by_at).to eq_time(decide_by_at)
  end

  it "ignores an invalid date" do
    post = create_topic(decide_by_at: 1.day.ago.iso8601)
    expect(post.topic.reload.decide_by_deadline).to be_nil
  end
end
