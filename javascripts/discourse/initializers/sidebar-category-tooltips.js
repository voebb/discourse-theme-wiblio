import { withPluginApi } from "discourse/lib/plugin-api";
import { customPanels } from "discourse/lib/sidebar/custom-sections";
import SidebarCategoryActivity from "../components/sidebar-category-activity";

export default {
  name: "wiblio-sidebar-category-tooltips",
  after: ["zlb-community-sidebar", "wiblio-general-nav-header"],

  initialize() {
    withPluginApi((api) => {
      const siteSettings = api.container.lookup("service:site-settings");
      if (!siteSettings.zlb_community_enabled) {
        return;
      }

      const panel = customPanels.find(({ key }) => key === "main");
      if (!panel) {
        return;
      }

      panel.sections = panel.sections.map((Section) => {
        if (!["forum", "general-nav"].includes(new Section().name)) {
          return Section;
        }

        return class extends Section {
          get links() {
            return super.links.map((link) => {
              Object.defineProperty(link, "title", {
                configurable: true,
                get() {
                  return this.text;
                },
              });
              if (link.subcategory) {
                Object.defineProperties(link, {
                  suffixComponent: {
                    configurable: true,
                    value: SidebarCategoryActivity,
                  },
                  suffixArgs: {
                    configurable: true,
                    value: { categoryId: link.subcategory.id },
                  },
                });
              }
              return link;
            });
          }
        };
      });
    });
  },
};
