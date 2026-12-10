# frozen_string_literal: true

module DiscourseDeadlines
  class OverdueTopicSerializer < ApplicationSerializer
    attributes :topic_id, :title, :url, :decide_by_at, :category_id, :username

    def title
      object.topic.title
    end

    def url
      object.topic.relative_url
    end

    def category_id
      object.topic.category_id
    end

    def username
      object.topic.user&.username
    end
  end
end
