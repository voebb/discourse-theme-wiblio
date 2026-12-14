import { module, test } from "qunit";
import sinon from "sinon";
import handleTopicCardClick from "../../discourse/lib/topic-card-navigation.js";

function eventFor(target, assert) {
  return {
    button: 0,
    target,
    preventDefault: () => assert.step("prevent"),
    stopPropagation: () => assert.step("stop"),
  };
}

module("Wiblio | Topic card navigation", function () {
  test("a card without a title link delegates to Discourse", function (assert) {
    const row = document.createElement("tr");

    handleTopicCardClick({
      context: { listContext: "discovery", event: eventFor(row, assert) },
      next: () => assert.step("fallback"),
    });

    assert.verifySteps(["fallback"]);
  });

  test("a background click navigates directly to the title link", function (assert) {
    const row = document.createElement("tr");
    const cell = row.insertCell();
    const title = document.createElement("a");
    title.className = "raw-topic-link";
    title.href = "/t/example/42/5";
    cell.append(title);
    const topic = { id: 42 };

    handleTopicCardClick({
      context: {
        listContext: "discovery",
        event: eventFor(cell, assert),
        topic,
        navigateToTopic(clickedTopic, href) {
          assert.strictEqual(clickedTopic, topic);
          assert.strictEqual(href, title.href);
          assert.step("navigate");
        },
      },
      next: () => assert.step("fallback"),
    });

    assert.verifySteps(["prevent", "stop", "navigate"]);
  });

  test("a background click honors the title link's new-window target", function (assert) {
    const row = document.createElement("tr");
    const cell = row.insertCell();
    const title = document.createElement("a");
    title.className = "raw-topic-link";
    title.href = "/t/example/42/5";
    title.target = "_blank";
    cell.append(title);
    const open = sinon.stub(window, "open");

    try {
      handleTopicCardClick({
        context: {
          listContext: "discovery",
          event: eventFor(cell, assert),
          navigateToTopic: () => assert.step("navigate"),
        },
        next: () => assert.step("fallback"),
      });

      assert.true(
        open.calledOnceWithExactly(title.href, "_blank", "noopener,noreferrer")
      );
      assert.verifySteps(["prevent", "stop"]);
    } finally {
      open.restore();
    }
  });

  test("nested interactive controls keep their own click behavior", function (assert) {
    const row = document.createElement("tr");
    const cell = row.insertCell();
    cell.innerHTML = `
      <a class="raw-topic-link" href="/t/example/42"></a>
      <label><span></span></label>
      <span role="link"></span>
      <summary></summary>
      <div contenteditable="true"></div>
    `;
    for (const target of cell.querySelectorAll(
      "label span, [role], summary, div"
    )) {
      handleTopicCardClick({
        context: {
          listContext: "discovery",
          event: eventFor(target, assert),
          navigateToTopic: () => assert.step("navigate"),
        },
        next: () => assert.step("fallback"),
      });
      assert.verifySteps(["fallback"], target.outerHTML);
    }
  });

  test("selecting text prevents navigation only inside the selected card", function (assert) {
    const row = document.createElement("tr");
    const cell = row.insertCell();
    cell.innerHTML =
      '<a class="raw-topic-link" href="/t/example/42"></a>Excerpt';
    const selection = sinon.stub(window, "getSelection").returns({
      isCollapsed: false,
      containsNode: (node) => node === row,
    });
    try {
      const clickCell = (target) =>
        handleTopicCardClick({
          context: {
            listContext: "discovery",
            event: eventFor(target, assert),
            navigateToTopic: () => assert.step("navigate"),
          },
          next: () => assert.step("fallback"),
        });
      clickCell(cell);
      assert.verifySteps([]);
      clickCell(row.cloneNode(true).firstChild);
      assert.verifySteps(["prevent", "stop", "navigate"]);
    } finally {
      selection.restore();
    }
  });

  test("a nested button keeps the original click behavior", function (assert) {
    const button = document.createElement("button");

    handleTopicCardClick({
      context: { listContext: "discovery", event: eventFor(button, assert) },
      next: () => assert.step("fallback"),
    });

    assert.verifySteps(["fallback"]);
  });

  test("the topic excerpt follows its own link", function (assert) {
    const row = document.createElement("tr");
    const cell = row.insertCell();
    const excerpt = document.createElement("a");
    excerpt.className = "topic-excerpt";
    excerpt.href = "/t/example/42";
    cell.append(excerpt);

    handleTopicCardClick({
      context: { listContext: "discovery", event: eventFor(excerpt, assert) },
      next: () => assert.step("fallback"),
    });

    assert.verifySteps(["fallback"]);
  });
});
