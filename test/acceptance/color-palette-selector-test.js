import { click, settled, visit } from "@ember/test-helpers";
import { test } from "qunit";
import cookie, { removeCookie } from "discourse/lib/cookie";
import Session from "discourse/models/session";
import { acceptance } from "discourse/tests/helpers/qunit-helpers";

for (const loggedIn of [false, true]) {
  acceptance(
    `Wiblio | Color palette selector | ${loggedIn ? "user" : "anonymous"}`,
    function (needs) {
      if (loggedIn) {
        needs.user();
      }
      needs.settings({ interface_color_selector: "header" });
      needs.site({
        user_color_schemes: [
          { id: 101, theme_id: 1, name: "Wiblio Default", is_dark: false },
          { id: 102, theme_id: 1, name: "Wiblio Dark", is_dark: true },
          { id: 103, theme_id: 1, name: "Wiblio Neutral", is_dark: false },
          { id: 104, theme_id: 99, name: "Wiblio Neutral", is_dark: false },
        ],
      });

      needs.hooks.beforeEach(function () {
        this.themeMeta = document.createElement("meta");
        this.themeMeta.name = "discourse_theme_id";
        this.themeMeta.content = "1";
        document.head.prepend(this.themeMeta);
        Session.current().setProperties({
          darkModeAvailable: true,
          defaultColorSchemeIsDark: false,
        });
      });

      needs.hooks.afterEach(function () {
        this.themeMeta.remove();
        document.documentElement.classList.remove("wiblio-neutral-palette");
        removeCookie("color_scheme_id", { path: "/" });
        removeCookie("forced_color_mode", { path: "/" });
      });

      test("Neutral selects this theme's palette and forces light mode", async function (assert) {
        await visit("/latest");
        await click(".interface-color-selector");
        assert
          .dom(".interface-color-selector__neutral-option")
          .hasText("Neutral", "Neutral is available in the header menu");

        await click(".interface-color-selector__neutral-option");

        assert.strictEqual(
          cookie("color_scheme_id"),
          "103",
          "the current theme's palette is remembered"
        );
        assert.strictEqual(
          cookie("forced_color_mode"),
          "light",
          "Neutral remains light even with a dark system preference"
        );
        assert
          .dom(".interface-color-selector__neutral-option")
          .doesNotExist("the menu closes");
      });

      test("the current color mode describes the Neutral palette", async function (assert) {
        const neutralScheme = document.createElement("link");
        neutralScheme.className = "light-scheme";
        neutralScheme.dataset.schemeId = "103";
        document.head.prepend(neutralScheme);

        try {
          await visit("/latest");
          this.owner
            .lookup("service:interface-color")
            .forceLightMode({ flipStylesheets: false });
          await settled();

          assert
            .dom(".interface-color-selector")
            .hasAttribute("data-current-mode", "neutral")
            .hasAttribute("aria-label", /Neutral/i);
        } finally {
          neutralScheme.remove();
        }
      });

      test("Dark is reported while Neutral remains the light palette", async function (assert) {
        const neutralScheme = document.createElement("link");
        neutralScheme.className = "light-scheme";
        neutralScheme.dataset.schemeId = "103";
        document.head.prepend(neutralScheme);

        try {
          await visit("/latest");
          this.owner
            .lookup("service:interface-color")
            .forceDarkMode({ flipStylesheets: false });
          await settled();

          assert
            .dom(".interface-color-selector")
            .hasAttribute("data-current-mode", "dark")
            .hasAttribute("aria-label", /Dark/i);
        } finally {
          neutralScheme.remove();
        }
      });

      for (const mode of ["light", "dark", "auto"]) {
        test(`${mode} restores the Wiblio light palette`, async function (assert) {
          cookie("color_scheme_id", "103", { path: "/" });
          await visit("/latest");
          await click(".interface-color-selector");
          await click(`.interface-color-selector__${mode}-option`);

          assert.strictEqual(
            cookie("color_scheme_id"),
            "101",
            "the original light palette is restored"
          );
          assert.strictEqual(
            cookie("forced_color_mode"),
            mode,
            "the requested color mode is remembered"
          );
        });
      }
    }
  );
}
