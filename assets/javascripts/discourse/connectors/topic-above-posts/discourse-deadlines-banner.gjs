import Component from "@glimmer/component";
import DecideByBanner from "../../components/decide-by-banner.gjs";

export default class DiscourseDeadlinesBannerConnector extends Component {
  static shouldRender(_outletArgs, { siteSettings }) {
    return siteSettings.discourse_deadlines_enabled;
  }

  <template><DecideByBanner @topic={{@outletArgs.model}} /></template>
}
