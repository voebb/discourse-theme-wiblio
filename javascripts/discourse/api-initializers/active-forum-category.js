import { themePrefix } from "virtual:theme";
import { apiInitializer } from "discourse/lib/api";
import { i18n } from "discourse-i18n";
import resolveCommunityCategory from "../lib/community-category-context";
import updateForumCategoryButtons from "../lib/forum-category-buttons";

export default apiInitializer((api) => {
  api.onPageChange(() => {
    const router = api.container.lookup("service:router");
    const category = router.currentRoute?.attributes?.category;
    const communityCategory = resolveCommunityCategory({
      category,
      enabled: api.container.lookup("service:site-settings")
        .zlb_community_enabled,
      communityCategoryService: api.container.lookup(
        "service:community-category-service"
      ),
    });
    const resetUrl =
      communityCategory && category.id !== communityCategory.id
        ? `${communityCategory.url}/all`
        : null;

    updateForumCategoryButtons(document, {
      categoryUrl: communityCategory ? category.url : null,
      resetUrl,
      resetLabel: resetUrl && i18n(themePrefix("clear_category_selection")),
    });
  });
});
