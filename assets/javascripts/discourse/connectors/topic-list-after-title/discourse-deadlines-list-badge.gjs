import Component from "@glimmer/component";
import DecideByListBadge from "../../components/decide-by-list-badge.gjs";

export default class DiscourseDeadlinesListBadgeConnector extends Component {
  static shouldRender(outletArgs, { siteSettings }) {
    return (
      siteSettings.discourse_deadlines_enabled &&
      !!outletArgs.topic?.decide_by_at
    );
  }

  <template>
    <DecideByListBadge @decideByAt={{@outletArgs.topic.decide_by_at}} />
  </template>
}
