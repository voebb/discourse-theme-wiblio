import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  // Keep native profile links, without the user card intercepting clicks.
  api.renderInOutlet("user-card-content-container", <template></template>);
});
