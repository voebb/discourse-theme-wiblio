import { hash } from "@ember/helper";
import { trackedObject } from "@ember/reactive/collections";
import { clearRender, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import sinon from "sinon";
import { themePrefix } from "virtual:theme";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import { i18n } from "discourse-i18n";
import SidebarCategoryActivity from "../../discourse/components/sidebar-category-activity.gjs";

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

    test("two badges share the category count and tracking subscription", async function (assert) {
      const count = sinon.spy(this.tracking, "countNewAndUnread");
      const subscribe = sinon.spy(this.tracking, "onStateChange");
      const unsubscribe = sinon.spy(this.tracking, "offStateChange");
      const state = trackedObject({ showSecondBadge: true });

      await render(
        <template>
          <SidebarCategoryActivity @suffixArgs={{this.suffixArgs}} />
          {{#if state.showSecondBadge}}
            <SidebarCategoryActivity @suffixArgs={{this.suffixArgs}} />
          {{/if}}
        </template>
      );

      assert.strictEqual(count.callCount, 1, "initial count is shared");
      assert.strictEqual(subscribe.callCount, 1, "one tracking subscription");

      count.resetHistory();
      this.tracking.loadStates([
        {
          topic_id: 990004,
          category_id: this.categoryId,
          last_read_post_number: null,
          created_in_new_period: true,
          is_seen: false,
        },
      ]);
      await settled();
      assert.strictEqual(count.callCount, 1, "one count for a tracking change");
      assert.dom(".w-sidebar-category-activity").exists({ count: 2 });

      state.showSecondBadge = false;
      await settled();
      assert.strictEqual(unsubscribe.callCount, 0, "one badge still listens");

      count.resetHistory();
      this.tracking.modifyStateProp(990004, "is_seen", true);
      await settled();
      assert.strictEqual(count.callCount, 1);
      assert.dom(".w-sidebar-category-activity").doesNotExist();

      await clearRender();
      assert.strictEqual(
        unsubscribe.callCount,
        1,
        "last badge releases tracking"
      );
      count.resetHistory();
      this.tracking.modifyStateProp(990004, "is_seen", false);
      assert.strictEqual(count.callCount, 0, "no count without a badge");
    });

    test("a parent badge includes activity in child categories", async function (assert) {
      const store = this.owner.lookup("service:store");
      const child = store.createRecord("category", {
        id: 990005,
        slug: "activity-child",
        parent_category_id: this.categoryId,
      });
      const categories = this.site.categories;
      this.site.set("categories", [...categories, child]);

      try {
        this.tracking.loadStates([
          {
            topic_id: 990005,
            category_id: child.id,
            last_read_post_number: null,
            created_in_new_period: true,
            is_seen: false,
          },
        ]);
        await render(
          <template>
            <SidebarCategoryActivity @suffixArgs={{this.suffixArgs}} />
            <SidebarCategoryActivity @suffixArgs={{hash categoryId=child.id}} />
          </template>
        );

        assert.dom(".w-sidebar-category-activity").exists({ count: 2 });
      } finally {
        await clearRender();
        this.site.set("categories", categories);
      }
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
      const count = sinon.spy();
      const subscribe = sinon.spy();
      this.owner.register(
        "service:topic-tracking-state",
        { countNewAndUnread: count, onStateChange: subscribe },
        { instantiate: false }
      );
      await render(
        <template>
          <SidebarCategoryActivity @suffixArgs={{hash categoryId=1}} />
        </template>
      );
      assert
        .dom(".w-sidebar-category-activity")
        .doesNotExist("anonymous visitors see no dot");
      assert.strictEqual(count.callCount, 0);
      assert.strictEqual(subscribe.callCount, 0);
    });
  }
);
