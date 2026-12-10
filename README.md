# discourse-deadlines

Adds a "decide by" date to topics. The topic author (in the composer or later) or staff can set, change or clear it. The topic shows the date with a countdown, or "Overdue" once it passes, and topic lists show a compact indicator. When the date passes, a scheduled job adds a small-action post to the topic and notifies the author and users watching the topic, once per deadline. Admins get a list of open overdue topics, oldest first.

Meta topic: TODO

## Installation

Follow the [plugin install guide](https://meta.discourse.org/t/install-a-plugin/19157) with this repository's git URL.

## Settings

| Setting | Default | Description |
|---|---|---|
| `discourse_deadlines_enabled` | false | Enables the plugin. |
| `discourse_deadlines_allowed_categories` | empty | Categories whose topics can have a decide-by date. Empty allows all categories. |

## Behavior

- The date picker chooses a day; the deadline is the end of that day in the setter's local time zone. Dates must be in the future.
- Changing the date re-arms a deadline that already fired, so it fires again for the new date.
- Authors can set dates only while the topic is open; staff can always set them.
- Every 5 minutes, due deadlines are processed. Closed or archived topics are marked handled without a post or notifications.
- Users can opt out under Preferences > Notifications.
- Admin page: Admin > Plugins > Decide by > Overdue topics.

## License

MIT
