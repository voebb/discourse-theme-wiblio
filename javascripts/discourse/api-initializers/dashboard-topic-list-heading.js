import { themePrefix } from "virtual:theme";
import { apiInitializer } from "discourse/lib/api";
import { i18n } from "discourse-i18n";

const CONTAINER_SELECTOR = ".zlb-community-dashboard-topic-list";
const TOPIC_LIST_SELECTOR = ".qa-dashboard-topic-list";
const HEADING_CLASS = "w-dashboard-topic-list-heading";

function updateHeading() {
  const container = document.querySelector(CONTAINER_SELECTOR);
  const topicList = container?.querySelector(TOPIC_LIST_SELECTOR);
  const heading = container?.querySelector(`.${HEADING_CLASS}`);

  if (!topicList) {
    heading?.remove();
    return;
  }

  if (heading) {
    if (heading.nextElementSibling !== topicList) {
      container.insertBefore(heading, topicList);
    }
    return;
  }

  const newHeading = document.createElement("h2");
  newHeading.className = `${HEADING_CLASS} zlb-community-highlighted-title`;
  newHeading.textContent = i18n(themePrefix("dashboard_topic_list_heading"));
  container.insertBefore(newHeading, topicList);
}

export default apiInitializer((api) => {
  const router = api.container.lookup("service:router");
  let observer;

  api.onPageChange(() => {
    observer?.disconnect();

    if (router.currentRouteName !== "zlbCommunityDashboard") {
      return;
    }

    const outlet = document.querySelector("#main-outlet");
    if (!outlet) {
      return;
    }

    observer = new MutationObserver(updateHeading);
    observer.observe(outlet, { childList: true, subtree: true });
    updateHeading();
  });
});
