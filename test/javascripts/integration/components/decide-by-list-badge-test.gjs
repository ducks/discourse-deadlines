import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import DecideByListBadge from "discourse/plugins/discourse-deadlines/discourse/components/decide-by-list-badge";

module("Integration | Component | DecideByListBadge", function (hooks) {
  setupRenderingTest(hooks);

  test("shows the time left", async function (assert) {
    const decideByAt = new Date(
      Date.now() + 3 * 24 * 60 * 60 * 1000 + 60 * 60 * 1000
    ).toISOString();

    await render(
      <template><DecideByListBadge @decideByAt={{decideByAt}} /></template>
    );

    assert
      .dom(".discourse-deadlines-list-badge")
      .hasText("3d", "shows compact days")
      .doesNotHaveClass("discourse-deadlines-list-badge--overdue");
  });

  test("marks overdue dates", async function (assert) {
    const decideByAt = new Date(Date.now() - 60 * 1000).toISOString();

    await render(
      <template><DecideByListBadge @decideByAt={{decideByAt}} /></template>
    );

    assert
      .dom(".discourse-deadlines-list-badge")
      .hasText("Overdue", "shows overdue")
      .hasClass("discourse-deadlines-list-badge--overdue");
  });

  test("renders nothing without a date", async function (assert) {
    await render(<template><DecideByListBadge /></template>);

    assert.dom(".discourse-deadlines-list-badge").doesNotExist();
  });
});
