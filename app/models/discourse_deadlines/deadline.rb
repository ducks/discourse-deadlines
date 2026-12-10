# frozen_string_literal: true

module DiscourseDeadlines
  class Deadline < ActiveRecord::Base
    self.table_name = "discourse_deadlines"

    belongs_to :topic
    belongs_to :set_by_user, class_name: "User", optional: true

    validates :topic_id, presence: true
    validates :decide_by_at, presence: true

    scope :pending, -> { where(notified_at: nil) }
    scope :due, ->(now = Time.zone.now) { pending.where("decide_by_at <= ?", now) }

    def overdue?(now = Time.zone.now)
      decide_by_at <= now
    end
  end
end

# == Schema Information
#
# Table name: discourse_deadlines
#
#  id             :bigint           not null, primary key
#  decide_by_at   :datetime         not null
#  notified_at    :datetime
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  set_by_user_id :bigint
#  topic_id       :bigint           not null
#
# Indexes
#
#  idx_discourse_deadlines_pending            (decide_by_at) WHERE (notified_at IS NULL)
#  index_discourse_deadlines_on_decide_by_at  (decide_by_at)
#  index_discourse_deadlines_on_topic_id      (topic_id) UNIQUE
#
