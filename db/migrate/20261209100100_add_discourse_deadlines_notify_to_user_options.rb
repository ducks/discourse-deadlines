# frozen_string_literal: true

class AddDiscourseDeadlinesNotifyToUserOptions < ActiveRecord::Migration[8.1]
  def change
    add_column :user_options, :discourse_deadlines_notify, :boolean, default: true, null: false
  end
end
