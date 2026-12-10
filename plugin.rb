# frozen_string_literal: true

# name: discourse-deadlines
# about: Adds a "decide by" date to topics, with countdowns, overdue notifications and an admin overview.
# meta_topic_id: TODO
# version: 0.1
# authors: Jake Goldsborough
# url: https://github.com/ducks/discourse-deadlines
# required_version: 2026.11.0-latest

enabled_site_setting :discourse_deadlines_enabled

register_asset "stylesheets/common/index.scss"
register_svg_icon "clock"
register_svg_icon "hourglass-end"

module ::DiscourseDeadlines
  PLUGIN_NAME = "discourse-deadlines"
end

require_relative "lib/discourse_deadlines/engine"

after_initialize do
  reloadable_patch do
    ::Topic.prepend(DiscourseDeadlines::TopicExtension)
    ::Guardian.prepend(DiscourseDeadlines::GuardianExtension)
  end

  add_admin_route "discourse_deadlines.admin.title", "discourse-deadlines", use_new_show_route: true

  UserUpdater::OPTION_ATTR.push(:discourse_deadlines_notify)
  add_to_serializer(:user_option, :discourse_deadlines_notify) { object.discourse_deadlines_notify }

  add_to_serializer(
    :topic_view,
    :decide_by_at,
    include_condition: -> { object.topic.decide_by_deadline.present? },
  ) { object.topic.decide_by_deadline.decide_by_at }

  add_to_serializer(:topic_view, :can_set_decide_by) { scope.can_set_decide_by?(object.topic) }

  TopicList.on_preload do |topics, _topic_list|
    if SiteSetting.discourse_deadlines_enabled && topics.present?
      ActiveRecord::Associations::Preloader.new(
        records: topics,
        associations: :decide_by_deadline,
      ).call
    end
  end

  add_to_serializer(
    :topic_list_item,
    :decide_by_at,
    include_condition: -> { object.decide_by_deadline.present? },
  ) { object.decide_by_deadline.decide_by_at }

  add_permitted_post_create_param(:decide_by_at)

  on(:topic_created) do |topic, opts, user|
    next if !SiteSetting.discourse_deadlines_enabled
    next if opts[:decide_by_at].blank? || user.blank?

    DiscourseDeadlines::SetDeadline.call(
      params: {
        topic_id: topic.id,
        decide_by_at: opts[:decide_by_at],
      },
      guardian: user.guardian,
    )
  end
end
