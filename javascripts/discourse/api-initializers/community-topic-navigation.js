import { apiInitializer } from "discourse/lib/api";
import resolveCommunityCategory from "../lib/community-category-context";

export default apiInitializer((api) => {
  const siteSettings = api.container.lookup("service:site-settings");
  if (!siteSettings.zlb_community_enabled) {
    return;
  }

  const router = api.container.lookup("service:router");
  const communityCategoryService = api.container.lookup(
    "service:community-category-service"
  );

  api.registerValueTransformer("navigation-bar-dropdown-mode", ({ value }) => {
    const category = router.currentRoute?.attributes?.category;
    if (
      router.currentRouteName?.startsWith("discovery.") &&
      resolveCommunityCategory({
        category,
        enabled: siteSettings.zlb_community_enabled,
        communityCategoryService,
      })
    ) {
      return false;
    }

    return value;
  });
});
