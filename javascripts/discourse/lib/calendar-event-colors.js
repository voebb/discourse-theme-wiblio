const DOT_EVENT_SELECTOR = ".fc-daygrid-dot-event";
const DOT_SELECTOR = ".fc-daygrid-event-dot";
const EVENT_SELECTOR = `.fc-h-event, .fc-v-event, ${DOT_EVENT_SELECTOR}`;

function updateEventColor(event) {
  // FullCalendar puts the color of timed month entries on the dot's border.
  const color =
    event.style.backgroundColor ||
    event.querySelector(DOT_SELECTOR)?.style.borderColor ||
    "var(--fc-event-bg-color)";

  if (event.style.getPropertyValue("--w-calendar-event-color") !== color) {
    event.style.setProperty("--w-calendar-event-color", color);
  }
}

export default function observeCalendarEventColors(calendarElement) {
  calendarElement.querySelectorAll(EVENT_SELECTOR).forEach(updateEventColor);

  const observer = new MutationObserver((mutations) => {
    const events = new Set();

    for (const { type, target, addedNodes } of mutations) {
      if (target instanceof Element) {
        if (target.matches(EVENT_SELECTOR)) {
          events.add(target);
        }

        if (type === "childList" || target.matches(DOT_SELECTOR)) {
          const dotEvent = target.closest(DOT_EVENT_SELECTOR);
          if (dotEvent) {
            events.add(dotEvent);
          }
        }
      }

      for (const node of addedNodes) {
        if (node instanceof Element) {
          if (node.matches(EVENT_SELECTOR)) {
            events.add(node);
          }
          node
            .querySelectorAll(EVENT_SELECTOR)
            .forEach((event) => events.add(event));
        }
      }
    }

    for (const event of events) {
      if (calendarElement.contains(event)) {
        updateEventColor(event);
      }
    }
  });
  observer.observe(calendarElement, {
    childList: true,
    subtree: true,
    attributes: true,
    attributeFilter: ["style"],
  });

  return () => observer.disconnect();
}
