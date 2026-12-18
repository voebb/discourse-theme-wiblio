import { themePrefix } from "virtual:theme";
import { apiInitializer } from "discourse/lib/api";
import getURL from "discourse/lib/get-url";
import { i18n } from "discourse-i18n";
import observeLegacyCommunityDashboard from "../lib/community-dashboard.js";

function limitCategoryHeight(dashboard) {
  const forum = dashboard.querySelector(".qa-dashboard-forum");
  const grid = forum?.querySelector(".w-community-grid--forum");
  const tile = grid?.firstElementChild;
  if (!tile) {
    return;
  }

  // The number of rows depends on the available width and the visible categories.
  const limit = () => {
    const { gridTemplateRows, rowGap } = getComputedStyle(grid);
    const rows = gridTemplateRows.split(" ").length;
    const nonGridHeight =
      forum.getBoundingClientRect().height -
      grid.getBoundingClientRect().height;
    const height =
      nonGridHeight +
      rows * tile.getBoundingClientRect().width +
      (rows - 1) * parseFloat(rowGap);
    forum.style.setProperty("--w-forum-max-height", `${height}px`);
  };

  let frame;
  const observer = new ResizeObserver(() => {
    cancelAnimationFrame(frame);
    frame = requestAnimationFrame(limit);
  });
  observer.observe(forum);
  observer.observe(grid);
  observer.observe(tile);
  limit();
  return () => {
    observer.disconnect();
    cancelAnimationFrame(frame);
    forum.style.removeProperty("--w-forum-max-height");
  };
}

export default apiInitializer((api) => {
  const router = api.container.lookup("service:router");
  let disconnect;

  api.onPageChange(() => {
    disconnect?.();
    disconnect = undefined;
    if (router.currentRouteName !== "zlbCommunityDashboard") {
      return;
    }

    const model = router.currentRoute?.attributes;
    const categoryId = model?.community?.category?.id;
    const dashboard = document.querySelector(
      "#main-outlet .w-community-grid--dashboard"
    );
    if (!categoryId || !dashboard) {
      return;
    }

    const stopSizing = limitCategoryHeight(dashboard);
    const stopLinks = observeLegacyCommunityDashboard(dashboard, {
      headingText: i18n(themePrefix("dashboard_topic_list_heading")),
      links: [
        {
          selector: ".w-community-upcoming-events .w-community-card",
          href: router.urlFor("zlbCommunityCalendar", categoryId),
          title: i18n("zlb_community.sidebar.calendar"),
        },
        {
          selector: ".qa-dashboard-forum",
          href: model.category?.url || getURL(`/c/${categoryId}`),
          title: i18n("zlb_community.sidebar.forum"),
        },
      ],
    });
    disconnect = () => {
      stopSizing?.();
      stopLinks?.();
    };
  });
});
