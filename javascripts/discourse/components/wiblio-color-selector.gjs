import { fn } from "@ember/helper";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import InterfaceColorSelector from "discourse/components/interface-color-selector";
import DMenu from "discourse/float-kit/components/d-menu";
import { reload } from "discourse/helpers/page-reloader";
import { updateColorSchemeCookie } from "discourse/lib/color-scheme-picker";
import DButton from "discourse/ui-kit/d-button";
import DDropdownMenu from "discourse/ui-kit/d-dropdown-menu";
import { i18n } from "discourse-i18n";
import { wiblioColorPalette } from "../lib/wiblio-color-palettes";

export default class WiblioColorSelector extends InterfaceColorSelector {
  @service site;

  get currentMode() {
    return this.interfaceColor.colorMode || "auto";
  }

  get options() {
    const options = [
      { mode: "light", icon: "sun" },
      { mode: "dark", icon: "moon" },
      { mode: "auto", icon: "circle-half-stroke" },
    ].map((option) => ({
      ...option,
      label: i18n(`sidebar.footer.interface_color_selector.${option.mode}`),
    }));

    if (wiblioColorPalette(this.site, "neutral")) {
      options.splice(1, 0, {
        mode: "neutral",
        icon: "sun",
        label: i18n(themePrefix("neutral_palette")),
      });
    }

    return options;
  }

  @action
  selectMode(mode, dMenu) {
    const palette = wiblioColorPalette(
      this.site,
      mode === "neutral" ? "neutral" : "light"
    );
    const lightSchemeId =
      document.querySelector("link.light-scheme")?.dataset.schemeId;

    if (palette) {
      updateColorSchemeCookie(palette.id);
    }

    if (mode === "dark") {
      this.interfaceColor.forceDarkMode();
    } else if (mode === "auto") {
      this.interfaceColor.useAutoMode();
    } else {
      this.interfaceColor.forceLightMode();
    }

    dMenu.close();
    if (palette && palette.id !== Number(lightSchemeId)) {
      reload();
    }
  }

  <template>
    {{#if this.interfaceColor.selectorAvailableInHeader}}
      <li class="header-dropdown-toggle header-color-scheme-toggle">
        <DMenu
          @icon={{this.selectorIcon}}
          @triggerClass="btn-flat sidebar-footer-actions-button"
          @identifier="interface-color-selector"
          @animated={{false}}
          @ariaLabel={{i18n
            "sidebar.footer.interface_color_selector.aria_label"
            mode=this.currentMode
          }}
          @title={{i18n "sidebar.footer.interface_color_selector.title"}}
          class="interface-color-selector icon"
          data-current-mode={{this.currentMode}}
        >
          <:content as |dMenu|>
            <DDropdownMenu as |dropdown|>
              {{#each this.options as |option|}}
                <dropdown.item>
                  <DButton
                    class="interface-color-selector__{{option.mode}}-option"
                    @icon={{option.icon}}
                    @translatedLabel={{option.label}}
                    @action={{fn this.selectMode option.mode dMenu}}
                  />
                </dropdown.item>
              {{/each}}
            </DDropdownMenu>
          </:content>
        </DMenu>
      </li>
    {{/if}}
  </template>
}
