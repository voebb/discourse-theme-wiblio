import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  const siteSettings = api.container.lookup("service:site-settings");
  if (!siteSettings.zlb_community_enabled) {
    return;
  }

  const discovery = api.container.lookup("service:discovery");
  const communityCategoryService = api.container.lookup(
    "service:community-category-service"
  );

  const updateActiveSection = () => {
    const categoryIds = new Set();
    for (
      let category = discovery.category;
      category;
      category = category.parentCategory
    ) {
      categoryIds.add(Number(category.id));
    }

    // Body state also applies when the mobile sidebar is opened after navigation.
    document.body.classList.toggle(
      "w-sidebar-forum-active",
      categoryIds.has(Number(communityCategoryService?.communityCategoryId))
    );
    document.body.classList.toggle(
      "w-sidebar-general-nav-active",
      categoryIds.has(Number(siteSettings.zlb_community_nav_category))
    );
  };

  updateActiveSection();
  api.onPageChange(updateActiveSection);
});
