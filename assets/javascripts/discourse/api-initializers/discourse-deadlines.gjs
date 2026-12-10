import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  const siteSettings = api.container.lookup("service:site-settings");
  if (!siteSettings.discourse_deadlines_enabled) {
    return;
  }

  api.serializeOnCreate("decide_by_at");
  api.serializeToDraft("decide_by_at");
  api.addPostSmallActionIcon("decide_by_passed", "hourglass-end");
  api.replaceIcon(
    "notification.discourse_deadlines.notification.overdue",
    "hourglass-end"
  );
  api.addSaveableUserOption("discourse_deadlines_notify", {
    page: "notifications",
  });

  if (api.getCurrentUser()?.admin) {
    api.addAdminPluginConfigurationNav("discourse-deadlines", [
      {
        label: "discourse_deadlines.admin.overdue",
        route: "adminPlugins.show.discourse-deadlines-overdue",
      },
    ]);
  }
});
