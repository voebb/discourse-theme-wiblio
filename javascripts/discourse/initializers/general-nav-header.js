import { schedule } from "@ember/runloop";
import categoryStyleType from "discourse/lib/category-style-type";
import escape from "discourse/lib/escape";
import { getURLWithCDN } from "discourse/lib/get-url";
import { withPluginApi } from "discourse/lib/plugin-api";
import PreloadStore from "discourse/lib/preload-store";
import { customPanels } from "discourse/lib/sidebar/custom-sections";
import DiscourseURL from "discourse/lib/url";
import Category from "discourse/models/category";
import SidebarCategoryActivity from "../components/sidebar-category-activity.gjs";

function showCategoryActions(api) {
  // Keep the native actions, permission checks and translated titles.
  api.modifyClass(
    "component:sidebar/section",
    (Superclass) =>
      class extends Superclass {
        get showInlineHeaderActions() {
          return (
            this.args.sectionName === "categories" ||
            super.showInlineHeaderActions
          );
        }

        get isMultipleHeaderActions() {
          return (
            this.args.sectionName !== "categories" &&
            super.isMultipleHeaderActions
          );
        }
      }
  );

  api.modifyClass(
    "component:sidebar/user/categories-section",
    (Superclass) =>
      class extends Superclass {
        get headerActions() {
          return super.headerActions.map((action) => ({
            ...action,
            icon: action.id === "new-category" ? "plus" : "pencil",
          }));
        }
      }
  );
}

function extendCommunitySections(api, siteSettings) {
  const panel = customPanels.find(({ key }) => key === "main");
  if (!panel) {
    return;
  }

  const interfaceColor = api.container.lookup("service:interface-color");
  const session = api.container.lookup("service:session");
  const logoIcon = "wiblio-general-nav-logo";
  const communityWideIds = new Set(
    PreloadStore.get("wiblio:community-wide-category-ids")
  );

  api.registerIconRenderer({
    name: logoIcon,

    string({ id }) {
      if (id !== logoIcon) {
        return;
      }

      const logo = siteSettings.site_logo_small_url;
      const darkLogo = siteSettings.site_logo_small_dark_url;
      let darkMedia = "(prefers-color-scheme: dark)";
      if (session.defaultColorSchemeIsDark || interfaceColor.darkModeForced) {
        darkMedia = "all";
      } else if (!session.darkModeAvailable || interfaceColor.lightModeForced) {
        darkMedia = "none";
      }

      const source = darkLogo
        ? `<source srcset="${escape(getURLWithCDN(darkLogo))}" media="${darkMedia}">`
        : "";

      return `<picture class="d-icon w-general-nav-logo" aria-hidden="true">${source}<img src="${escape(getURLWithCDN(logo))}" alt=""></picture>`;
    },
  });

  panel.sections = panel.sections.map((Section) => {
    const { name } = new Section();
    if (name !== "forum" && name !== "general-nav") {
      return Section;
    }

    class CategorySection extends Section {
      get links() {
        return super.links?.map((link) => {
          // Wiblio uses the displayed text as the tooltip for truncated links.
          Object.defineProperty(link, "title", {
            configurable: true,
            get() {
              return this.text;
            },
          });

          const category = link.subcategory;
          if (!category) {
            return link;
          }

          const type = categoryStyleType(category.styleType) || "square";
          Object.defineProperties(link, {
            prefixType: { configurable: true, value: type },
            prefixValue: {
              configurable: true,
              value: type === "square" ? [category.color] : category[type],
            },
            prefixColor: { configurable: true, value: category.color },
            suffixType: { configurable: true, value: "icon" },
            suffixValue: {
              configurable: true,
              value:
                category.read_restricted && !communityWideIds.has(category.id)
                  ? "category.restricted"
                  : undefined,
            },
            suffixCSSClass: {
              configurable: true,
              value: "w-sidebar-category-lock",
            },
          });

          if (!link.suffixComponent) {
            Object.defineProperties(link, {
              suffixComponent: {
                configurable: true,
                value: SidebarCategoryActivity,
              },
              suffixArgs: {
                configurable: true,
                get() {
                  return { categoryId: this.subcategory?.id };
                },
              },
            });
          }
          return link;
        });
      }
    }

    if (name === "forum") {
      return CategorySection;
    }

    return class extends CategorySection {
      get actionsIcon() {
        return siteSettings.site_logo_small_url ? logoIcon : "far-note-sticky";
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
}

export default {
  name: "wiblio-general-nav-header",
  after: "inject-objects",

  initialize() {
    withPluginApi((api) => {
      showCategoryActions(api);
      const siteSettings = api.container.lookup("service:site-settings");
      if (siteSettings.zlb_community_enabled) {
        // The community plugin registers its sections during instance initialization.
        schedule("actions", null, extendCommunitySections, api, siteSettings);
      }
    });
  },
};
