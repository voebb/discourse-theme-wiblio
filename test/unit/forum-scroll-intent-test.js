import { module, test } from "qunit";
import createForumScrollIntent from "../../discourse/lib/forum-scroll-intent";

module("Wiblio | Forum navigation scroll intent", function () {
  test("a cancelled click cannot affect later navigation to the same URL", async function (assert) {
    const intent = createForumScrollIntent();
    intent.record("/c/example/42");

    await new Promise((resolve) => setTimeout(resolve, 0));
    intent.transitionStarted({});
    assert.strictEqual(intent.complete("/c/example/42"), undefined);
  });

  test("a microtask between click listeners keeps the intent alive", async function (assert) {
    const intent = createForumScrollIntent();
    intent.record("/c/example/42");

    await Promise.resolve();
    intent.transitionStarted({});
    assert.true(intent.complete("/c/example/42")());
  });

  test("only the chosen route can request scrolling", function (assert) {
    const intent = createForumScrollIntent();
    intent.record("/c/example/42?order=created");
    intent.transitionStarted({});
    assert.strictEqual(intent.complete("/c/other/43"), undefined);
  });

  test("a later navigation invalidates a queued scroll", function (assert) {
    const intent = createForumScrollIntent();
    intent.record("/c/example/42");
    intent.transitionStarted({});
    const isCurrent = intent.complete("/c/example/42");

    assert.true(isCurrent());
    intent.transitionStarted({});
    assert.false(isCurrent());
  });
});
