import { hash } from "@ember/helper";
import { clearRender, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import { themePrefix } from "virtual:theme";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import { i18n } from "discourse-i18n";
import SidebarCategoryActivity from "../../discourse/components/sidebar-category-activity";

module(
  "Wiblio | Integration | Component | SidebarCategoryActivity",
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.beforeEach(function () {
      this.tracking = this.owner.lookup("service:topic-tracking-state");
      this.categoryId = this.site.categories[0].id;
      this.suffixArgs = { categoryId: this.categoryId };
    });

    test("activity in another category does not show a dot", async function (assert) {
      this.tracking.loadStates([
        {
          topic_id: 990003,
          category_id: -99999,
          last_read_post_number: null,
          created_in_new_period: true,
          is_seen: false,
        },
      ]);
      await render(
        <template>
          <SidebarCategoryActivity @suffixArgs={{this.suffixArgs}} />
        </template>
      );
      assert
        .dom(".w-sidebar-category-activity")
        .doesNotExist(
          "unrelated category activity stays outside this indicator"
        );
    });

    test("new topics appear and disappear after being seen", async function (assert) {
      await render(
        <template>
          <SidebarCategoryActivity @suffixArgs={{this.suffixArgs}} />
        </template>
      );
      assert
        .dom(".w-sidebar-category-activity")
        .doesNotExist("no activity initially");

      this.tracking.loadStates([
        {
          topic_id: 990001,
          category_id: this.categoryId,
          last_read_post_number: null,
          created_in_new_period: true,
          is_seen: false,
        },
      ]);
      await settled();
      assert
        .dom(".w-sidebar-category-activity")
        .exists("new topic shows the dot");
      assert
        .dom(".w-sidebar-category-activity")
        .hasAttribute(
          "aria-label",
          i18n(themePrefix("sidebar_category_activity")),
          "activity has an accessible description"
        );

      this.tracking.modifyStateProp(990001, "is_seen", true);
      await settled();
      assert
        .dom(".w-sidebar-category-activity")
        .doesNotExist("seen activity hides the dot");
    });

    test("unread replies disappear when read and subscriptions are cleaned up", async function (assert) {
      this.tracking.loadStates([
        {
          topic_id: 990002,
          category_id: this.categoryId,
          last_read_post_number: 1,
          highest_post_number: 2,
          notification_level: 2,
        },
      ]);
      const callbackCount = Object.keys(
        this.tracking.stateChangeCallbacks
      ).length;
      await render(
        <template>
          <SidebarCategoryActivity @suffixArgs={{this.suffixArgs}} />
        </template>
      );
      assert
        .dom(".w-sidebar-category-activity")
        .exists("unread reply shows the dot");

      this.tracking.updateSeen(990002, 2);
      await settled();
      assert
        .dom(".w-sidebar-category-activity")
        .doesNotExist("reading the reply hides the dot");

      await clearRender();
      assert.strictEqual(
        Object.keys(this.tracking.stateChangeCallbacks).length,
        callbackCount,
        "destroying the indicator removes its subscription"
      );
    });
  }
);

module(
  "Wiblio | Integration | Component | SidebarCategoryActivity | Anonymous",
  function (hooks) {
    setupRenderingTest(hooks, { anonymous: true });

    test("anonymous visitors have no personal activity indicator", async function (assert) {
      await render(
        <template>
          <SidebarCategoryActivity @suffixArgs={{hash categoryId=1}} />
        </template>
      );
      assert
        .dom(".w-sidebar-category-activity")
        .doesNotExist("anonymous visitors see no dot");
    });
  }
);
