import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import ForumCategoryBreadcrumbs from "../../discourse/components/forum-category-breadcrumbs";

module("Wiblio | Forum category breadcrumbs", function (hooks) {
  setupRenderingTest(hooks);

  test("ordinary discovery renders without the community category service", async function (assert) {
    this.owner.unregister("service:community-category-service");
    // Installations can retain the setting even when the plugin is absent.
    this.siteSettings.zlb_community_enabled = true;
    const outletArgs = { category: this.site.categories[0] };

    await render(
      <template>
        <ForumCategoryBreadcrumbs @outletArgs={{outletArgs}} />
        <p data-test-discovery>Discovery list</p>
      </template>
    );

    assert.dom(".w-forum-breadcrumbs").doesNotExist();
    assert.dom("[data-test-discovery]").isVisible();
  });
});
