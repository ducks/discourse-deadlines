import moment from "moment";
import { i18n } from "discourse-i18n";

const MINUTE = 60 * 1000;
const HOUR = 60 * MINUTE;
const DAY = 24 * HOUR;

// Splits the time left until a decide-by date into the largest whole unit.
export function decideByStatus(decideByAt, now = new Date()) {
  if (!decideByAt) {
    return null;
  }

  const remaining = new Date(decideByAt).getTime() - now.getTime();
  if (remaining <= 0) {
    return { overdue: true };
  }

  if (remaining >= DAY) {
    return { overdue: false, unit: "days", count: Math.floor(remaining / DAY) };
  }
  if (remaining >= HOUR) {
    return {
      overdue: false,
      unit: "hours",
      count: Math.floor(remaining / HOUR),
    };
  }
  return {
    overdue: false,
    unit: "minutes",
    count: Math.max(1, Math.floor(remaining / MINUTE)),
  };
}

export function decideByCountdown(status, { compact = false } = {}) {
  if (!status) {
    return "";
  }
  if (status.overdue) {
    return i18n("discourse_deadlines.overdue");
  }
  const group = compact ? "compact" : "remaining";
  return i18n(`discourse_deadlines.${group}.${status.unit}`, {
    count: status.count,
  });
}

export function categoryAllowsDecideBy(siteSettings, categoryId) {
  if (!siteSettings.discourse_deadlines_enabled) {
    return false;
  }
  const allowed = (siteSettings.discourse_deadlines_allowed_categories || "")
    .split("|")
    .filter(Boolean)
    .map(Number);
  return allowed.length === 0 || allowed.includes(Number(categoryId));
}

// The date pickers choose a day; the deadline is the end of that day locally.
export function endOfLocalDay(dateString) {
  return moment(dateString, "YYYY-MM-DD").endOf("day").toISOString();
}

export function localDateString(decideByAt) {
  return decideByAt ? moment(decideByAt).format("YYYY-MM-DD") : null;
}

export function formatDecideByDate(decideByAt) {
  return decideByAt ? moment(decideByAt).format("LL") : "";
}
