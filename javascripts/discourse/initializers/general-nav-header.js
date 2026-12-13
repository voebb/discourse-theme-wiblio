import escape from "discourse/lib/escape";
import { getURLWithCDN } from "discourse/lib/get-url";
import { withPluginApi } from "discourse/lib/plugin-api";
import { customPanels } from "discourse/lib/sidebar/custom-sections";
import DiscourseURL from "discourse/lib/url";
import Category from "discourse/models/category";
import communitySidebar from "discourse/plugins/wiblio/discourse/initializers/community-sidebar" with {
  discourseImport: "optional",
};
import legacyCommunitySidebar from "discourse/plugins/zlb-community/discourse/initializers/community-sidebar" with {
  discourseImport: "optional",
};

export default {
  name: "wiblio-general-nav-header",
  after: (communitySidebar ?? legacyCommunitySidebar)?.name ?? "inject-objects",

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

      const interfaceColor = api.container.lookup("service:interface-color");
      const session = api.container.lookup("service:session");
      const logoIcon = "wiblio-general-nav-logo";

      api.registerIconRenderer({
        name: logoIcon,

        string({ id }) {
          if (id !== logoIcon) {
            return;
          }

          const logo = siteSettings.site_logo_small_url;
          const darkLogo = siteSettings.site_logo_small_dark_url;
          let darkMedia = "(prefers-color-scheme: dark)";
          if (
            session.defaultColorSchemeIsDark ||
            interfaceColor.darkModeForced
          ) {
            darkMedia = "all";
          } else if (
            !session.darkModeAvailable ||
            interfaceColor.lightModeForced
          ) {
            darkMedia = "none";
          }

          const source = darkLogo
            ? `<source srcset="${escape(getURLWithCDN(darkLogo))}" media="${darkMedia}">`
            : "";

          return `<picture class="d-icon w-general-nav-logo" aria-hidden="true">${source}<img src="${escape(getURLWithCDN(logo))}" alt=""></picture>`;
        },
      });

      panel.sections = panel.sections.map((Section) => {
        if (new Section().name !== "general-nav") {
          return Section;
        }

        return class extends Section {
          get actionsIcon() {
            return siteSettings.site_logo_small_url
              ? logoIcon
              : "far-note-sticky";
          }

          get actions() {
            const category = Category.findById(
              siteSettings.zlb_community_nav_category
            );

            return category
              ? [
                  {
                    id: "wiblio-general-nav-category",
                    title: category.displayName,
                    action: () => DiscourseURL.routeTo(category.path),
                  },
                ]
              : [];
          }
        };
      });
    });
  },
};
