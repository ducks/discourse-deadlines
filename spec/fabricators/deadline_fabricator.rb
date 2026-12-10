# frozen_string_literal: true

Fabricator(:discourse_deadlines_deadline, class_name: "DiscourseDeadlines::Deadline") do
  topic
  decide_by_at { 3.days.from_now }
end

Fabricator(:discourse_deadlines_overdue_deadline, from: :discourse_deadlines_deadline) do
  decide_by_at { 1.day.ago }
end
