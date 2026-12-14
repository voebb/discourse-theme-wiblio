import { click, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import sinon from "sinon";
import TopicList from "discourse/components/topic-list/list";
import BulkSelectHelper from "discourse/lib/bulk-select-helper";
import { withPluginApi } from "discourse/lib/plugin-api";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import HighContextTopicCard from "../../discourse/components/card/high-context-topic-card.gjs";
import topicListColumns from "../../discourse/initializers/topic-list-columns.gjs";

function renderCard(topic) {
  return render(
    <template>
      <table>
        <tbody>
          <tr class="topic-list-item">
            <HighContextTopicCard @topic={{topic}} @hideCategory={{true}} />
          </tr>
        </tbody>
      </table>
    </template>
  );
}

const EventBadge = <template>
  {{#if @outletArgs.topic.event_starts_at}}
    <span class="test-event-date">{{@outletArgs.topic.event_starts_at}}</span>
  {{/if}}
</template>;

module("Wiblio | High-context topic card", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.topic = this.owner.lookup("service:store").createRecord("topic", {
      id: 501,
      title: "Assigned topic",
      slug: "assigned-topic",
      fancy_title: "Assigned topic",
      posts_count: 1,
      created_at: "2026-07-01T10:00:00Z",
      bumped_at: "2026-07-01T11:00:00Z",
    });
  });

  test("renders the event connector after the topic title", async function (assert) {
    withPluginApi((api) =>
      api.renderInOutlet("topic-list-after-title", EventBadge)
    );
    this.topic.set("event_starts_at", "2026-07-01T10:00:00Z");
    await renderCard(this.topic);

    assert
      .dom(".hc-topic-card__title .test-event-date")
      .hasText("2026-07-01T10:00:00Z");
  });

  test("ordinary post badges respect the list setting and nested topics use the new-replies dot", async function (assert) {
    topicListColumns.initialize(this.owner);
    this.topic.setProperties({ unread_posts: 2, unseen: true });
    const nested = this.owner.lookup("service:store").createRecord("topic", {
      id: 502,
      title: "Nested topic",
      slug: "nested-topic",
      fancy_title: "Nested topic",
      posts_count: 2,
      unread_posts: 1,
      unseen: true,
      created_at: "2026-07-01T10:00:00Z",
      is_nested_view: true,
      has_new_replies: true,
    });
    const topics = [this.topic, nested];

    await render(
      <template>
        <TopicList
          @listContext="discovery"
          @topics={{topics}}
          @showTopicPostBadges={{false}}
        />
      </template>
    );

    assert.dom(".hc-topic-card .unread-posts").doesNotExist();
    assert.dom(".hc-topic-card .new-topic").doesNotExist();
    assert.dom(".hc-topic-card .new-replies").exists({ count: 1 });
  });

  test("an ordinary card shows unread badges when allowed", async function (assert) {
    this.topic.set("unread_posts", 2);
    const topic = this.topic;
    await render(
      <template>
        <table><tbody><tr class="topic-list-item">
              <HighContextTopicCard
                @topic={{topic}}
                @showTopicPostBadges={{true}}
              />
            </tr></tbody></table>
      </template>
    );

    assert.dom(".hc-topic-card .unread-posts").hasText("2");
  });

  test("a topic assigned to a group shows its name even without replies", async function (assert) {
    this.topic.set("assigned_to_group", { id: 49, name: "support" });
    await renderCard(this.topic);

    assert.dom(".hc-topic-card__assigned-name").hasText("support");
    assert
      .dom(".hc-topic-card__assigned .sr-only")
      .hasText("Topic assigned to support");
    assert.dom(".hc-topic-card__last-reply").doesNotExist();
  });

  test("a post assigned to a group shows its name and available post number", async function (assert) {
    this.topic.set("indirectly_assigned_to", {
      6001: { assigned_to: { name: "quality" }, post_number: 7 },
      6002: { assigned_to: { username: "mel" } },
    });
    await renderCard(this.topic);

    assert.dom(".hc-topic-card__assigned").exists({ count: 2 });
    assert
      .dom(".hc-topic-card__assigned:first-child .sr-only")
      .hasText("Post #7 assigned to quality");
    assert
      .dom(".hc-topic-card__assigned:last-child .sr-only")
      .hasText("Post assigned to mel");
    assert
      .dom(".hc-topic-card__assigned:first-child .hc-topic-card__assigned-name")
      .hasText("quality");
    assert
      .dom(".hc-topic-card__assigned:first-child .hc-topic-card__assigned-post")
      .hasText("#7");
    assert
      .dom(".hc-topic-card__assigned:last-child .hc-topic-card__assigned-name")
      .hasText("mel");
    assert
      .dom(".hc-topic-card__assigned:last-child .hc-topic-card__assigned-post")
      .doesNotExist();
  });

  test("direct user assignments and reply activity share the card context", async function (assert) {
    this.topic.setProperties({
      assigned_to_user: { id: 20, username: "alice" },
      posts_count: 2,
    });
    await renderCard(this.topic);

    assert.dom(".hc-topic-card__assigned-name").hasText("alice");
    assert.dom(".hc-topic-card__last-reply").includesText("Last activity");
    assert.dom(".hc-topic-card__replies").hasAttribute("aria-label", "1 reply");
  });

  test("solved and pinned status labels are available to screen readers on a narrow viewport", async function (assert) {
    sinon
      .stub(this.owner.lookup("service:capabilities"), "viewport")
      .value({ sm: false });
    this.topic.setProperties({ has_accepted_answer: true, pinned: true });

    await renderCard(this.topic);

    assert.dom(".hc-topic-card__status.--solved .sr-only").hasText("Solved");
    assert.dom(".hc-topic-card__status.--pinned .sr-only").hasText("Pinned");
  });

  test("solved and hot status labels are visible on a wide viewport", async function (assert) {
    sinon
      .stub(this.owner.lookup("service:capabilities"), "viewport")
      .value({ sm: true });
    this.topic.setProperties({ has_accepted_answer: true, is_hot: true });

    await renderCard(this.topic);

    assert.dom(".hc-topic-card__status.--solved").hasText("Solved");
    assert.dom(".hc-topic-card__status.--hot").hasText("Hot");
    assert.dom(".hc-topic-card__status-tags .sr-only").doesNotExist();
  });

  test("the pin badge and row follow the viewer's pin state for a globally pinned topic", async function (assert) {
    topicListColumns.initialize(this.owner);
    this.topic.setProperties({
      pinned: true,
      pinned_globally: true,
      unpinned: false,
    });
    const topics = [this.topic];

    await render(
      <template>
        <TopicList
          @hideCategory={{true}}
          @listContext="discovery"
          @topics={{topics}}
        />
      </template>
    );

    assert.dom(".hc-topic-card__status.--pinned").hasText("Pinned");
    assert.dom(".topic-list-item").hasClass("--has-status-card");

    this.topic.setProperties({ pinned: false, unpinned: true });
    await settled();

    assert.dom(".hc-topic-card__status.--pinned").doesNotExist();
    assert.dom(".topic-list-item").doesNotHaveClass("--has-status-card");

    this.topic.setProperties({ pinned: true, unpinned: false });
    await settled();

    assert.dom(".hc-topic-card__status.--pinned").hasText("Pinned");
    assert.dom(".topic-list-item").hasClass("--has-status-card");
  });

  test("bulk selection uses one checkbox in a table cell for each high-context card", async function (assert) {
    topicListColumns.initialize(this.owner);
    const topics = [this.topic];
    const bulkSelectHelper = new BulkSelectHelper(this);
    bulkSelectHelper.toggleBulkSelect();

    await render(
      <template>
        <TopicList
          @bulkSelectHelper={{bulkSelectHelper}}
          @canBulkSelect={{true}}
          @hideCategory={{true}}
          @listContext="discovery"
          @topics={{topics}}
        />
      </template>
    );

    assert
      .dom(".topic-list-item.--high-context input.bulk-select")
      .exists({ count: 1 });
    assert
      .dom(".topic-list-item.--high-context > td label[for='bulk-select-501']")
      .exists();
    await click("#bulk-select-501");
    assert.deepEqual(bulkSelectHelper.selected, topics);
  });
});
