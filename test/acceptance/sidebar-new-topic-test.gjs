import { trackedObject } from "@ember/reactive/collections";
import { click, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import sinon from "sinon";
import { withPluginApi } from "discourse/lib/plugin-api";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import SidebarNewTopic from "../../discourse/components/sidebar-new-topic.gjs";

module("Wiblio | Integration | Component | SidebarNewTopic", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    [this.forumCategory, this.navCategory] = this.site.categories;
    this.forumCategory.set("permission", 1);
    this.navCategory.set("permission", 1);
    this.siteSettings.zlb_community_nav_category = this.navCategory.id;
    // The plugin initializer has already looked up and cached this service.
    this.owner.unregister("service:community-category-service");
    this.owner.register(
      "service:community-category-service",
      { communityCategory: this.forumCategory },
      { instantiate: false }
    );
    this.openComposer = sinon.stub();
    this.owner.unregister("service:composer");
    this.owner.register(
      "service:composer",
      { openNewTopic: this.openComposer },
      { instantiate: false }
    );
    this.showModal = sinon.stub(this.owner.lookup("service:modal"), "show");
  });

  async function renderSidebar() {
    await render(
      <template>
        <nav class="sidebar-container">
          <div class="sidebar-section" data-section-name="forum"></div>
          <div class="sidebar-section" data-section-name="general-nav"></div>
          <SidebarNewTopic />
        </nav>
      </template>
    );
  }

  test("disabled topic type selection opens the composer with each section's category", async function (assert) {
    this.siteSettings.wiblio_topic_type_selection_enabled = false;
    await renderSidebar();

    await click('[data-section-name="forum"] .w-sidebar-new-topic__button');
    assert.true(
      this.openComposer.calledWithExactly({ category: this.forumCategory }),
      "forum selects its main category"
    );
    await click(
      '[data-section-name="general-nav"] .w-sidebar-new-topic__button'
    );
    assert.true(
      this.openComposer.calledWithExactly({ category: this.navCategory }),
      "general navigation selects its configured main category"
    );
    assert.false(
      this.showModal.called,
      "disabled selection does not open a popup"
    );
  });

  test("a section without create permission has no new topic action", async function (assert) {
    this.navCategory.set("permission", 2);
    await renderSidebar();

    assert
      .dom('[data-section-name="forum"] .w-sidebar-new-topic__button')
      .exists();
    assert
      .dom('[data-section-name="general-nav"] .w-sidebar-new-topic__button')
      .doesNotExist();
  });

  test("each sidebar adds its button only to its own sections", async function (assert) {
    await render(
      <template>
        <div
          class="sidebar-section"
          data-section-name="forum"
          data-test-unrelated
        ></div>
        <nav class="sidebar-container">
          <div class="sidebar-section" data-section-name="forum"></div>
          <SidebarNewTopic />
        </nav>
        <div class="sidebar-hamburger-dropdown">
          <div class="sidebar-section" data-section-name="general-nav"></div>
          <SidebarNewTopic />
        </div>
      </template>
    );

    assert
      .dom("[data-test-unrelated] .w-sidebar-new-topic__button")
      .doesNotExist();
    assert
      .dom(".sidebar-container .w-sidebar-new-topic__button")
      .exists({ count: 1 });
    assert
      .dom(".sidebar-hamburger-dropdown .w-sidebar-new-topic__button")
      .exists({ count: 1 });
  });

  test("the button follows a replacement section in a mounted sidebar", async function (assert) {
    this.state = trackedObject({ showOriginal: true });
    await render(
      <template>
        <nav class="sidebar-container">
          {{#if this.state.showOriginal}}
            <div
              class="sidebar-section"
              data-section-name="forum"
              data-test-original
            ></div>
          {{else}}
            <div
              class="sidebar-section"
              data-section-name="forum"
              data-test-replacement
            ></div>
          {{/if}}
          <SidebarNewTopic />
        </nav>
      </template>
    );

    assert.dom("[data-test-original] .w-sidebar-new-topic__button").exists();
    this.state.showOriginal = false;
    await settled();
    assert
      .dom("[data-test-replacement] .w-sidebar-new-topic__button")
      .exists({ count: 1 });
  });

  test("a reused sidebar section follows its current category and permissions", async function (assert) {
    this.siteSettings.wiblio_topic_type_selection_enabled = false;
    this.state = trackedObject({ name: "forum" });
    await render(
      <template>
        <nav class="sidebar-container">
          <div
            class="sidebar-section"
            data-section-name={{this.state.name}}
          ></div>
          <SidebarNewTopic />
        </nav>
      </template>
    );
    assert.dom(".w-sidebar-new-topic__button").exists({ count: 1 });
    this.state.name = "general-nav";
    await settled();
    await click(".w-sidebar-new-topic__button");
    assert.true(
      this.openComposer.calledOnceWithExactly({ category: this.navCategory })
    );
    this.state.name = "other";
    await settled();
    assert.dom(".w-sidebar-new-topic__button").doesNotExist();
  });

  test("the create-topic hook receives each section's category", async function (assert) {
    const categories = [];
    withPluginApi((api) => {
      api.registerBehaviorTransformer(
        "create-topic-button-click",
        ({ context }) => {
          categories.push(context.category.id);
        }
      );
    });
    await renderSidebar();
    await click('[data-section-name="forum"] .w-sidebar-new-topic__button');
    await click(
      '[data-section-name="general-nav"] .w-sidebar-new-topic__button'
    );
    assert.deepEqual(categories, [this.forumCategory.id, this.navCategory.id]);
    assert.false(
      this.openComposer.called,
      "the composer waits for type selection"
    );
  });
});
