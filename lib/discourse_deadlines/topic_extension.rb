# frozen_string_literal: true

module DiscourseDeadlines
  module TopicExtension
    def self.prepended(base)
      base.has_one :decide_by_deadline,
                   class_name: "DiscourseDeadlines::Deadline",
                   dependent: :delete
    end
  end
end
