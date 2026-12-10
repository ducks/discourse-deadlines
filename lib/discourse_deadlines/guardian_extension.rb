# frozen_string_literal: true

module DiscourseDeadlines
  module GuardianExtension
    def can_use_decide_by_in_category?(category_id)
      return false if !SiteSetting.discourse_deadlines_enabled
      allowed = SiteSetting.discourse_deadlines_allowed_categories_map
      allowed.empty? || allowed.include?(category_id)
    end

    def can_set_decide_by?(topic)
      return false if !authenticated? || topic.blank?
      return false if topic.private_message?
      return false if !can_use_decide_by_in_category?(topic.category_id)
      return false if !can_see_topic?(topic)
      return true if is_staff?
      topic.user_id == user.id && !topic.closed? && !topic.archived?
    end

    def can_see_decide_by_overdue_list?
      SiteSetting.discourse_deadlines_enabled && is_admin?
    end
  end
end
