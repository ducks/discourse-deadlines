export default {
  resource: "admin.adminPlugins.show",
  path: "/plugins",
  map() {
    this.route("discourse-deadlines-overdue", { path: "overdue" });
  },
};
