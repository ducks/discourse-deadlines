import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";

export default class DiscourseDeadlinesOverdueRoute extends DiscourseRoute {
  async model() {
    const result = await ajax("/decide-by/admin/overdue.json");
    return result.overdue_topics;
  }
}
