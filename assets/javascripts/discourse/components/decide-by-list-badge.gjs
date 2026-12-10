import Component from "@glimmer/component";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { decideByCountdown, decideByStatus } from "../lib/decide-by-status.js";

export default class DecideByListBadge extends Component {
  get status() {
    return decideByStatus(this.args.decideByAt);
  }

  get label() {
    return decideByCountdown(this.status, { compact: true });
  }

  get title() {
    return i18n("discourse_deadlines.list_title", {
      countdown: decideByCountdown(this.status),
    });
  }

  <template>
    {{#if this.status}}
      <span
        class="discourse-deadlines-list-badge
          {{if this.status.overdue 'discourse-deadlines-list-badge--overdue'}}"
        title={{this.title}}
      >
        {{dIcon "clock"}}
        {{this.label}}
      </span>
    {{/if}}
  </template>
}
