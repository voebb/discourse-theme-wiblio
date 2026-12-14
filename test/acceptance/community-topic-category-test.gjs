import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import PluginOutlet from "discourse/components/plugin-outlet";
import TopicCategory from "discourse/components/topic-category";
import lazyHash from "discourse/helpers/lazy-hash";
import { withPluginApi } from "discourse/lib/plugin-api";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import { hasCategoryLinkOutlet } from "../../discourse/api-initializers/community-topic-category.gjs";

async function renderTopicCategory(topic) {
  await render(
    <template>
      <PluginOutlet
        @name="topic-category-wrapper"
        @outletArgs={{lazyHash topic=topic}}
      >
        <TopicCategory class="topic-category" @topic={{topic}} />
      </PluginOutlet>
    </template>
  );
}

module("Wiblio | Community topic category outlets", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    [this.category, this.community] = this.site.categories.filter(
      (category) => !category.isUncategorizedCategory
    );
    this.siteSettings.tagging_enabled = true;
    this.siteSettings.zlb_community_enabled = true;
    this.owner.unregister("service:community-category-service");
    this.topic = this.owner.lookup("service:store").createRecord("topic", {
      id: 501,
      title: "Test topic",
      category_id: this.category.id,
    });
  });

  function registerCommunity(context) {
    context.owner.register(
      "service:community-category-service",
      { communityCategoryIdForCategory: () => context.community.id },
      { instantiate: false }
    );
  }

  test("normal categories fall back to the Discourse badge if the service is missing", async function (assert) {
    await renderTopicCategory(this.topic);

    assert.dom(".badge-category__name").hasText(this.category.displayName);
    assert.dom(".w-community-topic-category__badge").doesNotExist();
  });

  test("community badges leave the tag and extension outlets available", async function (assert) {
    registerCommunity(this);
    withPluginApi((api) => {
      if (hasCategoryLinkOutlet) {
        api.renderInOutlet(
          "topic-category-tags-wrapper",
          <template>
            <span class="test-tag-outlet">Example tag</span>
          </template>
        );
      }
      api.renderInOutlet(
        "topic-category",
        <template>
          <span class="test-topic-category-outlet">Extension</span>
        </template>
      );
    });

    await renderTopicCategory(this.topic);

    assert.dom(".w-community-topic-category__badge").exists({ count: 2 });
    if (hasCategoryLinkOutlet) {
      assert.dom(".test-tag-outlet").hasText("Example tag");
    } else {
      assert.dom(".list-tags").exists();
    }
    assert.dom(".test-topic-category-outlet").hasText("Extension");
  });

  test("private messages keep the core category behavior even with a community category", async function (assert) {
    registerCommunity(this);
    this.topic.set("archetype", "private_message");

    await renderTopicCategory(this.topic);

    assert.dom(".badge-category").doesNotExist();
  });
});
