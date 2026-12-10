import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import DButton from "discourse/ui-kit/d-button";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import {
  decideByCountdown,
  decideByStatus,
  formatDecideByDate,
} from "../lib/decide-by-status.js";
import DecideByModal from "./modal/decide-by-modal.gjs";

export default class DecideByBanner extends Component {
  @service modal;

  get topic() {
    return this.args.topic;
  }

  get status() {
    return decideByStatus(this.topic.decide_by_at);
  }

  get countdown() {
    return decideByCountdown(this.status);
  }

  get canSet() {
    return this.topic.can_set_decide_by;
  }

  @action
  openModal() {
    this.modal.show(DecideByModal, { model: { topic: this.topic } });
  }

  <template>
    {{#if this.topic.decide_by_at}}
      <div
        class="discourse-deadlines-banner
          {{if this.status.overdue 'discourse-deadlines-banner--overdue'}}"
      >
        {{dIcon (if this.status.overdue "hourglass-end" "clock")}}
        <span class="discourse-deadlines-banner__label">
          {{i18n "discourse_deadlines.decide_by"}}
          {{formatDecideByDate this.topic.decide_by_at}}
        </span>
        <span class="discourse-deadlines-banner__countdown">
          {{this.countdown}}
        </span>
        {{#if this.canSet}}
          <DButton
            class="btn-flat btn-small discourse-deadlines-banner__edit"
            @action={{this.openModal}}
            @label="discourse_deadlines.edit"
          />
        {{/if}}
      </div>
    {{else if this.canSet}}
      <div class="discourse-deadlines-banner discourse-deadlines-banner--empty">
        <DButton
          class="btn-flat btn-small discourse-deadlines-banner__set"
          @action={{this.openModal}}
          @icon="clock"
          @label="discourse_deadlines.set"
        />
      </div>
    {{/if}}
  </template>
}
