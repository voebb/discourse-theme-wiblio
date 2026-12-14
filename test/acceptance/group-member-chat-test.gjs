import { click, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import sinon from "sinon";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import InlineChatButton from "../../discourse/connectors/group-index-table-row-after-username/inline-chat-button.gjs";

module("Wiblio | Group member chat", function (hooks) {
  setupRenderingTest(hooks);

  test("the member connector renders without a chat button when chat is unavailable to the viewer", async function (assert) {
    const outletArgs = { member: { username: "mel" } };

    await render(
      <template><InlineChatButton @outletArgs={{outletArgs}} /></template>
    );

    assert.dom(".chat-direct-message-btn").doesNotExist();
  });

  test("opens a direct conversation for the selected member", async function (assert) {
    const outletArgs = { member: { username: "mel" } };
    this.owner.unregister("service:chat");
    this.owner.register(
      "service:chat",
      {
        userCanDirectMessage: true,
        async upsertDmChannel({ usernames }) {
          assert.deepEqual(usernames, ["mel"]);
          return { routeModels: ["mel", 21] };
        },
      },
      { instantiate: false }
    );
    const router = this.owner.lookup("service:router");
    const transition = sinon.stub(router, "transitionTo");
    try {
      await render(
        <template><InlineChatButton @outletArgs={{outletArgs}} /></template>
      );
      assert.dom(".chat-direct-message-btn").hasAttribute("aria-label", /mel/);
      await click(".chat-direct-message-btn");
      assert.true(transition.calledOnceWithExactly("chat.channel", "mel", 21));
    } finally {
      transition.restore();
    }
  });
});
