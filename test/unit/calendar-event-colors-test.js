import { module, test } from "qunit";
import observeCalendarEventColors from "../../discourse/lib/calendar-event-colors.js";

const COLOR_PROPERTY = "--w-calendar-event-color";
const DEFAULT_COLOR = "var(--fc-event-bg-color)";

function calendarEvent(parent, className = "fc-v-event") {
  const event = parent.appendChild(document.createElement("a"));
  event.className = className;
  return event;
}

function calendarDot(color) {
  const dot = document.createElement("div");
  dot.className = "fc-daygrid-event-dot";
  dot.style.borderColor = color;
  return dot;
}

module("Wiblio | Calendar event colors", function () {
  test("timed month events follow the color of their dot", async function (assert) {
    const calendar = document.createElement("div");
    const event = calendarEvent(calendar, "fc-daygrid-dot-event");
    const dot = event.appendChild(calendarDot("#a32e27"));
    const disconnect = observeCalendarEventColors(calendar);

    try {
      assert.strictEqual(
        event.style.getPropertyValue(COLOR_PROPERTY),
        "rgb(163, 46, 39)"
      );

      dot.style.borderColor = "#4772a7";
      await Promise.resolve();
      assert.strictEqual(
        event.style.getPropertyValue(COLOR_PROPERTY),
        "rgb(71, 114, 167)"
      );

      const replacement = calendarDot("#20744d");
      dot.replaceWith(replacement);
      await Promise.resolve();
      assert.strictEqual(
        event.style.getPropertyValue(COLOR_PROPERTY),
        "rgb(32, 116, 77)"
      );

      replacement.remove();
      await Promise.resolve();
      assert.strictEqual(
        event.style.getPropertyValue(COLOR_PROPERTY),
        DEFAULT_COLOR
      );
    } finally {
      disconnect();
    }
  });

  test("new and recolored blocks stay scoped to the mounted calendar", async function (assert) {
    const page = document.createElement("div");
    const calendar = page.appendChild(document.createElement("div"));
    const outside = calendarEvent(page);
    outside.style.backgroundColor = "#20744d";
    const disconnect = observeCalendarEventColors(calendar);
    const block = calendarEvent(calendar);
    block.style.backgroundColor = "#146da0";
    await Promise.resolve();

    try {
      assert.strictEqual(
        block.style.getPropertyValue(COLOR_PROPERTY),
        "rgb(20, 109, 160)"
      );
      assert.strictEqual(outside.style.getPropertyValue(COLOR_PROPERTY), "");

      block.style.backgroundColor = "";
      await Promise.resolve();
      assert.strictEqual(
        block.style.getPropertyValue(COLOR_PROPERTY),
        DEFAULT_COLOR
      );
    } finally {
      disconnect();
    }

    block.style.backgroundColor = "#20744d";
    await Promise.resolve();
    assert.strictEqual(
      block.style.getPropertyValue(COLOR_PROPERTY),
      DEFAULT_COLOR
    );
  });
});
