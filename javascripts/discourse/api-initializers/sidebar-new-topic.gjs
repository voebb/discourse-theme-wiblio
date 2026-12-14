import { apiInitializer } from "discourse/lib/api";
import SidebarNewTopic from "../components/sidebar-new-topic";

export default apiInitializer((api) => {
  if (api.container.lookup("service:site-settings").zlb_community_enabled) {
    api.renderInOutlet("after-sidebar-sections", SidebarNewTopic);
  }
});
