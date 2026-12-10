import AdminConfigAreaEmptyList from "discourse/admin/components/admin-config-area-empty-list";
import DPageSubheader from "discourse/ui-kit/d-page-subheader";
import { i18n } from "discourse-i18n";
import { formatDecideByDate } from "discourse/plugins/discourse-deadlines/discourse/lib/decide-by-status";

export default <template>
  <div class="discourse-deadlines-overdue admin-detail">
    <DPageSubheader
      @descriptionLabel={{i18n "discourse_deadlines.admin.overdue_description"}}
      @titleLabel={{i18n "discourse_deadlines.admin.overdue"}}
    />
    {{#if @topics.length}}
      <table class="d-table discourse-deadlines-overdue__table">
        <thead class="d-table__header">
          <tr class="d-table__row">
            <th class="d-table__header-cell">
              {{i18n "discourse_deadlines.admin.topic"}}
            </th>
            <th class="d-table__header-cell">
              {{i18n "discourse_deadlines.admin.author"}}
            </th>
            <th class="d-table__header-cell">
              {{i18n "discourse_deadlines.admin.decide_by"}}
            </th>
          </tr>
        </thead>
        <tbody class="d-table__body">
          {{#each @topics as |topic|}}
            <tr
              class="d-table__row discourse-deadlines-overdue__row"
              data-topic-id={{topic.topic_id}}
            >
              <td class="d-table__cell --overview">
                <a href={{topic.url}}>{{topic.title}}</a>
              </td>
              <td class="d-table__cell">{{topic.username}}</td>
              <td class="d-table__cell">
                {{formatDecideByDate topic.decide_by_at}}
              </td>
            </tr>
          {{/each}}
        </tbody>
      </table>
    {{else}}
      <AdminConfigAreaEmptyList
        @emptyLabel="discourse_deadlines.admin.no_overdue"
      />
    {{/if}}
  </div>
</template>
