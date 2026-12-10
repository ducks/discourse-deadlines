import Component from "@glimmer/component";
import PreferenceCheckbox from "discourse/components/preference-checkbox";
import { i18n } from "discourse-i18n";

export default class DiscourseDeadlinesNotifications extends Component {
  static shouldRender(_outletArgs, { siteSettings }) {
    return siteSettings.discourse_deadlines_enabled;
  }

  <template>
    <div class="control-group discourse-deadlines-notifications">
      <label class="control-label">{{i18n "discourse_deadlines.title"}}</label>
      <PreferenceCheckbox
        class="pref-discourse-deadlines-notify"
        @checked={{@outletArgs.model.user_option.discourse_deadlines_notify}}
        @labelKey="discourse_deadlines.notify_preference"
      />
    </div>
  </template>
}
