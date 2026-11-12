import { apiInitializer } from "discourse/lib/api";

const EVENT_SELECTOR = ".fc-h-event, .fc-v-event";

function updateEventColor(element) {
  if (!element.matches(EVENT_SELECTOR)) {
    return;
  }

  const color = element.style.backgroundColor || "var(--fc-event-bg-color)";
  if (element.style.getPropertyValue("--w-calendar-event-color") !== color) {
    element.style.setProperty("--w-calendar-event-color", color);
  }
}

export default apiInitializer((api) => {
  let observer;

  api.onPageChange(() => {
    observer?.disconnect();

    const outlet = document.querySelector("#main-outlet");
    if (!outlet) {
      return;
    }

    // The calendar exposes its resolved category/tag color only as an inline style.
    observer = new MutationObserver((mutations) => {
      for (const mutation of mutations) {
        if (mutation.type === "attributes") {
          updateEventColor(mutation.target);
          continue;
        }

        for (const node of mutation.addedNodes) {
          if (node instanceof Element) {
            updateEventColor(node);
            node.querySelectorAll(EVENT_SELECTOR).forEach(updateEventColor);
          }
        }
      }
    });

    outlet.querySelectorAll(EVENT_SELECTOR).forEach(updateEventColor);
    observer.observe(outlet, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["style"],
    });
  });
});
