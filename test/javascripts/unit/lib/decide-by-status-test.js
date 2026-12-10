import { setupTest } from "ember-qunit";
import { module, test } from "qunit";
import {
  categoryAllowsDecideBy,
  decideByCountdown,
  decideByStatus,
} from "discourse/plugins/discourse-deadlines/discourse/lib/decide-by-status";

const NOW = new Date("2026-12-09T12:00:00Z");

module("Unit | Lib | decide-by-status", function (hooks) {
  setupTest(hooks);

  test("decideByStatus", function (assert) {
    assert.strictEqual(decideByStatus(null, NOW), null, "null without a date");
    assert.deepEqual(
      decideByStatus("2026-12-09T11:00:00Z", NOW),
      { overdue: true },
      "overdue once the date passed"
    );
    assert.deepEqual(
      decideByStatus("2026-12-12T13:00:00Z", NOW),
      { overdue: false, unit: "days", count: 3 },
      "whole days left"
    );
    assert.deepEqual(
      decideByStatus("2026-12-09T17:30:00Z", NOW),
      { overdue: false, unit: "hours", count: 5 },
      "hours left on the last day"
    );
    assert.deepEqual(
      decideByStatus("2026-12-09T12:00:20Z", NOW),
      { overdue: false, unit: "minutes", count: 1 },
      "never shows zero minutes"
    );
  });

  test("decideByCountdown", function (assert) {
    assert.strictEqual(decideByCountdown({ overdue: true }), "Overdue");
    assert.strictEqual(
      decideByCountdown({ overdue: false, unit: "days", count: 1 }),
      "1 day left"
    );
    assert.strictEqual(
      decideByCountdown(
        { overdue: false, unit: "hours", count: 4 },
        { compact: true }
      ),
      "4h"
    );
  });

  test("categoryAllowsDecideBy", function (assert) {
    const settings = (allowed) => ({
      discourse_deadlines_enabled: true,
      discourse_deadlines_allowed_categories: allowed,
    });

    assert.true(categoryAllowsDecideBy(settings(""), 5), "empty allows all");
    assert.true(categoryAllowsDecideBy(settings("3|5"), 5), "listed category");
    assert.false(
      categoryAllowsDecideBy(settings("3|4"), 5),
      "unlisted category"
    );
    assert.false(
      categoryAllowsDecideBy({ discourse_deadlines_enabled: false }, 5),
      "plugin disabled"
    );
  });
});
