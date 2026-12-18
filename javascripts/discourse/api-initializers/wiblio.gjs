import { apiInitializer } from "discourse/lib/api";
import DiscourseURL, { userPath } from "discourse/lib/url";

export default apiInitializer((api) => {
  // Keep native profile links, without the user card intercepting clicks.
  api.renderInOutlet("user-card-content-container", <template></template>);

  // The topic header and composer preview prevent native link navigation.
  api.onAppEvent("topic-header:trigger-user-card", (username) => {
    DiscourseURL.routeTo(userPath(username.toLowerCase()));
  });
  api.onAppEvent("d-editor:preview-click-user-card", (link) => {
    if (
      link.origin === window.location.origin &&
      link.pathname.startsWith(`${userPath()}/`)
    ) {
      DiscourseURL.routeTo(link.pathname);
    }
  });
});
