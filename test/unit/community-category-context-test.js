import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import resolveCommunityCategory from "../../discourse/lib/community-category-context";

module("Wiblio | Community category context", function (hooks) {
  setupRenderingTest(hooks);

  test("an ordinary category works with the ZLB feature disabled or missing", function (assert) {
    const category = this.site.categories[0];
    const communityCategoryService = {
      communityCategoryIdForCategory() {
        assert.step("unused");
      },
    };

    for (const options of [
      { category, enabled: false, communityCategoryService },
      { category, enabled: true },
      { enabled: true, communityCategoryService },
    ]) {
      assert.strictEqual(resolveCommunityCategory(options), null);
    }

    assert.verifySteps([]);
  });

  test("an ordinary category keeps its core layout when its community cannot be resolved", function (assert) {
    const category = this.site.categories[0];
    for (const id of [null, -999999, category.id]) {
      const communityCategoryService = {
        communityCategoryIdForCategory(candidate) {
          assert.strictEqual(candidate, category);
          return id;
        },
      };
      assert.strictEqual(
        resolveCommunityCategory({
          category,
          enabled: true,
          communityCategoryService,
        }),
        id === category.id ? category : null
      );
    }
  });
});
