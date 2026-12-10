import Component from "@glimmer/component";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import moment from "moment";
import { i18n } from "discourse-i18n";
import {
  categoryAllowsDecideBy,
  endOfLocalDay,
  localDateString,
} from "../../lib/decide-by-status.js";

export default class DiscourseDeadlinesComposerField extends Component {
  static shouldRender(outletArgs, { siteSettings }) {
    return (
      siteSettings.discourse_deadlines_enabled &&
      outletArgs.model?.creatingTopic &&
      !outletArgs.model?.privateMessage
    );
  }

  @service siteSettings;

  get composer() {
    return this.args.outletArgs.model;
  }

  get show() {
    return categoryAllowsDecideBy(this.siteSettings, this.composer.categoryId);
  }

  get value() {
    return localDateString(this.composer.decide_by_at);
  }

  get minDate() {
    return moment().format("YYYY-MM-DD");
  }

  @action
  update(event) {
    const value = event.target.value;
    this.composer.decide_by_at = value ? endOfLocalDay(value) : null;
  }

  <template>
    {{#if this.show}}
      <div class="discourse-deadlines-composer-field">
        <label for="discourse-deadlines-composer-date">
          {{i18n "discourse_deadlines.composer_label"}}
        </label>
        <input
          id="discourse-deadlines-composer-date"
          min={{this.minDate}}
          type="date"
          value={{this.value}}
          {{on "change" this.update}}
        />
      </div>
    {{/if}}
  </template>
}
