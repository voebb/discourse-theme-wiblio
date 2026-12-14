import { visit } from "@ember/test-helpers";
import { test } from "qunit";
import { acceptance } from "discourse/tests/helpers/qunit-helpers";

const HEADING =
  ".w-dashboard-topic-list-heading, .w-community-dashboard-topic-list__heading";

acceptance("Wiblio | Dashboard topic list heading", function (needs) {
  needs.user();
  needs.settings({ zlb_community_enabled: true });
  needs.site({
    categories: [
      { id: 7, name: "Test Community", slug: "test-community" },
      { id: 8, name: "Empty Community", slug: "empty-community" },
    ],
  });
  needs.pretender((server, helper) => {
    const emptyTopicListResponse = {
      users: [],
      primary_groups: [],
      topic_list: { topics: [] },
    };

    server.get("/c/test-community/7/l/latest.json", () => {
      return helper.response({
        users: [],
        primary_groups: [],
        topic_list: {
          topics: [
            {
              id: 43,
              title: "A community topic",
              fancy_title: "A community topic",
              slug: "a-community-topic",
              posts_count: 1,
              reply_count: 0,
              like_count: 0,
              views: 0,
              bumped_at: "2024-01-02T00:00:00.000Z",
              created_at: "2024-01-02T00:00:00.000Z",
              posters: [],
            },
          ],
        },
      });
    });
    server.get("/c/test-community/7/l/hot.json", () => {
      return helper.response(emptyTopicListResponse);
    });
    server.get("/c/empty-community/8/l/latest.json", () => {
      return helper.response(emptyTopicListResponse);
    });
    server.get("/c/empty-community/8/l/hot.json", () => {
      return helper.response(emptyTopicListResponse);
    });
    server.get("/zlb-community/c/7/dashboard.json", () => {
      return helper.response({
        community: {
          name: "Test Community",
          category: { id: 7, slug: "test-community" },
        },
      });
    });
    server.get("/zlb-community/c/8/dashboard.json", () => {
      return helper.response({
        community: {
          name: "Empty Community",
          category: { id: 8, slug: "empty-community" },
        },
      });
    });
  });

  test("the heading appears only on a populated community dashboard", async function (assert) {
    await visit("/latest");
    assert
      .dom(HEADING)
      .doesNotExist("ordinary topic lists have no dashboard heading");

    // Public theme CI loads only Chat. Wiblio supplies the dashboard route.
    if (!this.owner.hasRegistration("service:community-category-service")) {
      return;
    }

    await visit("/zlb-community/c/7/dashboard");
    assert
      .dom(HEADING)
      .exists({ count: 1 }, "only one heading is rendered")
      .hasText(
        /^What the community says:?$/,
        "the populated list has a heading"
      );

    await visit("/zlb-community/c/8/dashboard");
    assert.dom(HEADING).doesNotExist("the empty topic list has no heading");
  });
});
