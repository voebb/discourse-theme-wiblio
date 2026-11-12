import { render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import TopicCardAvatar from "../../discourse/components/card/topic-card-avatar";

module(
  "Wiblio | Integration | Component | Card | TopicCardAvatar",
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.beforeEach(function () {
      this.originalSession = {
        darkModeAvailable: this.session.darkModeAvailable,
        defaultColorSchemeIsDark: this.session.defaultColorSchemeIsDark,
      };
      this.session.setProperties({
        darkModeAvailable: true,
        defaultColorSchemeIsDark: false,
      });
      this.interfaceColor = this.owner.lookup("service:interface-color");
      this.interfaceColor.colorMode = "dark";
      this.siteSettings.site_logo_small_url = new URL(
        "/uploads/system-logo.svg",
        window.location.origin
      ).href;
      this.siteSettings.site_logo_small_dark_url = new URL(
        "/uploads/system-logo-dark.svg",
        window.location.origin
      ).href;
      this.user = {
        id: -1,
        username: "system",
        avatar_template: "/uploads/system-logo.svg",
      };
    });

    hooks.afterEach(function () {
      this.session.setProperties(this.originalSession);
    });

    test("a relative system avatar matches the absolute site logo and follows color mode", async function (assert) {
      await render(
        <template>
          <TopicCardAvatar @user={{this.user}} @imageSize="medium" />
        </template>
      );

      assert
        .dom("picture source")
        .hasAttribute(
          "srcset",
          this.siteSettings.site_logo_small_dark_url,
          "the dark logo is available despite the different URL forms"
        );
      assert
        .dom("picture source")
        .hasAttribute("media", "all", "dark mode selects the dark logo");

      this.interfaceColor.colorMode = "light";
      await settled();

      assert
        .dom("picture source")
        .hasAttribute(
          "media",
          "none",
          "switching to light deselects the dark logo"
        );
      assert
        .dom("img.avatar")
        .hasAttribute(
          "src",
          this.user.avatar_template,
          "the light avatar is retained"
        );
    });

    test("a missing dark logo keeps the existing system avatar", async function (assert) {
      this.siteSettings.site_logo_small_dark_url = "";

      await render(
        <template>
          <TopicCardAvatar @user={{this.user}} @imageSize="tiny" />
        </template>
      );

      assert.dom("source").doesNotExist("no unavailable dark logo is selected");
      assert
        .dom("img.avatar")
        .hasAttribute(
          "src",
          this.user.avatar_template,
          "the system avatar remains"
        );
    });

    test("a custom system avatar is preserved", async function (assert) {
      this.user.avatar_template = "/uploads/custom-system-avatar.png";

      await render(
        <template>
          <TopicCardAvatar @user={{this.user}} @imageSize="medium" />
        </template>
      );

      assert
        .dom("source")
        .doesNotExist("custom avatars do not use the site logo");
      assert
        .dom("img.avatar")
        .hasAttribute(
          "src",
          this.user.avatar_template,
          "the custom avatar is retained"
        );
    });
  }
);
