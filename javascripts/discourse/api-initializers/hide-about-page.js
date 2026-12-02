import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  api.modifyClass(
    "route:about",
    (Superclass) =>
      class extends Superclass {
        beforeModel() {
          return this.router.replaceWith("/404");
        }
      },
    { pluginId: "wiblio-hide-about-page" }
  );
});
