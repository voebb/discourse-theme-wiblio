import { themePrefix } from "virtual:theme";
import I18n, { i18n } from "discourse-i18n";

export default {
  name: "wiblio-bulk-clear-all-label",

  initialize() {
    const bulkTranslations =
      I18n.translations[I18n.currentLocale()]?.js?.post_list?.bulk;

    if (bulkTranslations) {
      bulkTranslations.clear_all = i18n(themePrefix("bulk_clear_all"));
    }
  },
};
