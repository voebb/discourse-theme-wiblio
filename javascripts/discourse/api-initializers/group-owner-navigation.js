import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  const router = api.container.lookup("service:router");

  api.onPageChange(() => {
    const currentUser = api.getCurrentUser();
    let route = router.currentRoute;
    while (route && route.name !== "group") {
      route = route.parent;
    }

    document.body.classList.toggle(
      "w-group-owner-navigation",
      Boolean(
        route &&
        (currentUser?.admin ||
          currentUser?.moderator ||
          route.attributes?.is_group_owner)
      )
    );
  });
});
