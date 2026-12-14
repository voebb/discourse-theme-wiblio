import { apiInitializer } from "discourse/lib/api";
import { headerOffset } from "discourse/lib/offset-calculator";
import createForumScrollIntent from "../lib/forum-scroll-intent";

export default apiInitializer((api) => {
  const intent = createForumScrollIntent();
  const router = api.container.lookup("service:router");
  router.on("routeWillChange", intent.transitionStarted);

  document.addEventListener(
    "click",
    (event) => {
      if (
        event.defaultPrevented ||
        event.button !== 0 ||
        event.metaKey ||
        event.ctrlKey ||
        event.shiftKey ||
        event.altKey
      ) {
        return;
      }

      const link = event.target.closest(
        ".list-controls a[href], .w-forum-breadcrumbs a[href], .w-community-category-header .w-community-expander a[href]"
      );
      if (
        !link ||
        !document.querySelector(".w-community-category-header") ||
        link.hasAttribute("download") ||
        (link.target && link.target !== "_self")
      ) {
        return;
      }

      const destination = new URL(link.href);
      if (
        destination.origin === window.location.origin &&
        (destination.pathname !== window.location.pathname ||
          destination.search !== window.location.search)
      ) {
        intent.record(destination.pathname + destination.search);
      }
    },
    { capture: true }
  );

  api.onPageChange((url) => {
    const destination = new URL(
      url || window.location.href,
      window.location.origin
    );
    const locationKey = destination.pathname + destination.search;
    const isCurrent = intent.complete(locationKey);
    if (!isCurrent) {
      return;
    }

    // Wait until the new list and its sticky controls have their final layout.
    requestAnimationFrame(() => {
      if (
        !isCurrent() ||
        window.location.pathname + window.location.search !== locationKey
      ) {
        return;
      }

      const list = document.querySelector("#list-area");
      if (!list || !document.querySelector(".w-community-category-header")) {
        return;
      }

      let offset = headerOffset();
      for (const selector of [".list-controls", ".w-forum-breadcrumbs"]) {
        const element = document.querySelector(selector);
        if (!element) {
          continue;
        }
        const style = getComputedStyle(element);
        if (style.position === "sticky") {
          offset = Math.max(
            offset,
            (parseFloat(style.top) || 0) +
              element.getBoundingClientRect().height
          );
        }
      }

      window.scrollTo({
        top: Math.max(
          0,
          window.scrollY + list.getBoundingClientRect().top - offset
        ),
        behavior: "instant",
      });
    });
  });
});
