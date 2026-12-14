import { themePrefix } from "virtual:theme";
import { apiInitializer } from "discourse/lib/api";
import getURL from "discourse/lib/get-url";
import { i18n } from "discourse-i18n";
import observeLegacyCommunityDashboard from "../lib/community-dashboard.js";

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

    disconnect = observeLegacyCommunityDashboard(dashboard, {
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
  });
});
