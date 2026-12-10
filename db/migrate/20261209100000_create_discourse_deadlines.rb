# frozen_string_literal: true

class CreateDiscourseDeadlines < ActiveRecord::Migration[8.1]
  def change
    create_table :discourse_deadlines do |t|
      t.bigint :topic_id, null: false
      t.datetime :decide_by_at, null: false
      t.bigint :set_by_user_id
      t.datetime :notified_at
      t.timestamps
    end

    add_index :discourse_deadlines, :topic_id, unique: true
    add_index :discourse_deadlines,
              :decide_by_at,
              where: "notified_at IS NULL",
              name: "idx_discourse_deadlines_pending"
    add_index :discourse_deadlines, :decide_by_at
  end
end
