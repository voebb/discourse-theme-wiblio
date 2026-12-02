import { click, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import sinon from "sinon";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import { conditionalTest } from "discourse/tests/helpers/qunit-helpers";
import SelectTopicTypeModal from "discourse/plugins/zlb-topic-type-selection/discourse/components/select-topic-type-modal" with {
  discourseImport: "optional",
};
import SidebarNewTopic from "../../discourse/components/sidebar-new-topic";

module("Wiblio | Integration | Component | SidebarNewTopic", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    [this.forumCategory, this.navCategory] = this.site.categories;
    this.forumCategory.set("permission", 1);
    this.navCategory.set("permission", 1);
    this.siteSettings.zlb_community_nav_category = this.navCategory.id;
    this.owner.register(
      "service:community-category-service",
      { communityCategory: this.forumCategory },
      { instantiate: false }
    );
    this.openComposer = sinon.stub(
      this.owner.lookup("service:composer"),
      "openNewTopic"
    );
    this.showModal = sinon.stub(this.owner.lookup("service:modal"), "show");
  });

  async function renderSidebar() {
    await render(
      <template>
        <div class="sidebar-section" data-section-name="forum"></div>
        <div class="sidebar-section" data-section-name="general-nav"></div>
        <SidebarNewTopic />
      </template>
    );
  }

  test("disabled topic type selection opens the composer with each section's category", async function (assert) {
    this.siteSettings.zlb_topic_type_selection_enabled = false;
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

  conditionalTest(
    "enabled topic type selection opens the plugin popup with each section's category",
    !!SelectTopicTypeModal,
    async function (assert) {
      this.siteSettings.zlb_topic_type_selection_enabled = true;
      await renderSidebar();

      await click('[data-section-name="forum"] .w-sidebar-new-topic__button');
      assert.true(
        this.showModal.calledWithExactly(SelectTopicTypeModal, {
          model: { category: this.forumCategory },
        }),
        "forum passes its main category to the plugin popup"
      );
      await click(
        '[data-section-name="general-nav"] .w-sidebar-new-topic__button'
      );
      assert.true(
        this.showModal.calledWithExactly(SelectTopicTypeModal, {
          model: { category: this.navCategory },
        }),
        "general navigation passes its main category to the plugin popup"
      );
      assert.false(
        this.openComposer.called,
        "the composer waits for type selection"
      );
    }
  );
});
