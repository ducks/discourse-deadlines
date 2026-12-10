import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "discourse-deadlines-model-fields",
  before: "inject-discourse-objects",

  initialize() {
    withPluginApi((api) => {
      api.addModelField("topic", "decide_by_at");
    });
  },
};
