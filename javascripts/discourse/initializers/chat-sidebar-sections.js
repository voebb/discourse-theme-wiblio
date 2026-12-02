import { themePrefix } from "virtual:theme";
import { withPluginApi } from "discourse/lib/plugin-api";
import { customPanels } from "discourse/lib/sidebar/custom-sections";
import { i18n } from "discourse-i18n";

export default {
  name: "wiblio-chat-sidebar-sections",
  after: "chat-sidebar",

  initialize() {
    withPluginApi((api) => {
      const siteSettings = api.container.lookup("service:site-settings");
      const panel = customPanels.find(({ key }) => key === "chat");
      const enabled = siteSettings.zlb_community_enabled && panel;

      document.body.classList.toggle(
        "w-zlb-community-chat-sidebar",
        Boolean(enabled)
      );

      if (!enabled) {
        return;
      }

      panel.sections = panel.sections.map((Section) => {
        const sectionName = new Section().name;

        if (sectionName === "chat-channels") {
          return class extends Section {
            get actions() {
              return super.actions.map((action) => ({
                ...action,
                title: i18n(themePrefix("chat_join_channel")),
              }));
            }

            get actionsIcon() {
              return "plus";
            }
          };
        }

        if (sectionName === "chat-dms") {
          return class extends Section {
            get title() {
              return i18n(themePrefix("chat_direct_messages"));
            }

            get text() {
              return i18n(themePrefix("chat_direct_messages"));
            }

            get actionsIcon() {
              return "plus";
            }

            get actions() {
              return super.actions.map((action) => ({
                ...action,
                title: i18n(themePrefix("chat_new")),
              }));
            }

            get hideSectionHeader() {
              return false;
            }

            get links() {
              return super.links.filter((link) => link.name !== "new-chat-dm");
            }
          };
        }

        return Section;
      });
    });
  },
};
