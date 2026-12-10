import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import moment from "moment";
import Form from "discourse/components/form";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import DButton from "discourse/ui-kit/d-button";
import DModal from "discourse/ui-kit/d-modal";
import { i18n } from "discourse-i18n";
import { endOfLocalDay, localDateString } from "../../lib/decide-by-status.js";

export default class DecideByModal extends Component {
  @tracked saving = false;

  get topic() {
    return this.args.model.topic;
  }

  get formData() {
    return { date: localDateString(this.topic.decide_by_at) };
  }

  get minDate() {
    return moment().format("YYYY-MM-DD");
  }

  @action
  async save(data) {
    this.saving = true;
    try {
      const result = await ajax(`/decide-by/topics/${this.topic.id}.json`, {
        type: "PUT",
        data: { decide_by_at: endOfLocalDay(data.date) },
      });
      this.topic.decide_by_at = result.decide_by_at;
      this.args.closeModal();
    } catch (e) {
      popupAjaxError(e);
    } finally {
      this.saving = false;
    }
  }

  @action
  async clear() {
    this.saving = true;
    try {
      await ajax(`/decide-by/topics/${this.topic.id}.json`, {
        type: "DELETE",
      });
      this.topic.decide_by_at = null;
      this.args.closeModal();
    } catch (e) {
      popupAjaxError(e);
    } finally {
      this.saving = false;
    }
  }

  <template>
    <DModal
      class="discourse-deadlines-modal"
      @closeModal={{@closeModal}}
      @title={{i18n "discourse_deadlines.modal.title"}}
    >
      <:body>
        <Form @data={{this.formData}} @onSubmit={{this.save}} as |form|>
          <form.Field
            @name="date"
            @title={{i18n "discourse_deadlines.modal.date"}}
            @type="input"
            @validation="required"
            as |field|
          ><field.Control min={{this.minDate}} @type="date" /></form.Field>
          <form.Actions>
            <form.Submit
              class="discourse-deadlines-modal__save"
              @disabled={{this.saving}}
              @label="discourse_deadlines.modal.save"
            />
            {{#if this.topic.decide_by_at}}
              <DButton
                class="btn-danger discourse-deadlines-modal__clear"
                @action={{this.clear}}
                @disabled={{this.saving}}
                @label="discourse_deadlines.modal.clear"
              />
            {{/if}}
          </form.Actions>
        </Form>
      </:body>
    </DModal>
  </template>
}
