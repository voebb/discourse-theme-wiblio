import { module, test } from "qunit";
import updateForumCategoryButtons from "../../discourse/lib/forum-category-buttons.js";

const FIRST = "/c/community/first/42";
const SECOND = "/c/community/second/43";
const ALL = "/c/community/8/all";

function createFixture() {
  const root = document.createElement("div");
  const header = root.appendChild(document.createElement("section"));
  header.className = "w-community-category-header";

  function addGrid(parent) {
    const grid = parent.appendChild(document.createElement("div"));
    grid.className = "w-community-grid--category-expander";
    return grid;
  }

  return { root, forum: addGrid(header), outside: addGrid(root) };
}

function addButton(grid) {
  const button = grid.appendChild(document.createElement("a"));
  button.className = "w-community-category-button";
  button.setAttribute("href", FIRST);
  return button;
}

function update(root, categoryUrl = null) {
  updateForumCategoryButtons(root, {
    categoryUrl,
    resetUrl: categoryUrl ? ALL : null,
    resetLabel: "Clear selection",
  });
}

module("Wiblio | Forum category buttons", function () {
  test("a reused tile restores its latest category link", function (assert) {
    const { root, forum } = createFixture();
    const button = addButton(forum);

    update(root, FIRST);
    assert.strictEqual(button.getAttribute("href"), ALL);
    button.setAttribute("href", SECOND);

    update(root, SECOND);
    assert.true(button.classList.contains("is-active"));
    assert.strictEqual(button.getAttribute("href"), ALL);

    update(root);
    assert.strictEqual(button.getAttribute("href"), SECOND);
    assert.false(button.classList.contains("is-active"));
  });

  test("the reset chip preserves other accessible descriptions", function (assert) {
    const { root, forum } = createFixture();
    const button = addButton(forum);
    const second = addButton(forum);
    button.setAttribute("aria-describedby", "hint w-category-reset-extension");

    update(root, FIRST);
    const chip = button.querySelector(".w-forum-category-reset");
    assert.ok(chip.id);
    assert.notStrictEqual(
      chip.id,
      second.querySelector(".w-forum-category-reset").id
    );

    update(root, FIRST);
    assert.strictEqual(button.querySelector(".w-forum-category-reset"), chip);
    const description = "hint w-category-reset-extension " + chip.id;
    assert.strictEqual(button.getAttribute("aria-describedby"), description);
    button.setAttribute("aria-describedby", description + " later-hint");

    update(root);
    assert.strictEqual(
      button.getAttribute("aria-describedby"),
      "hint w-category-reset-extension later-hint"
    );
    assert.strictEqual(button.querySelector(".w-forum-category-reset"), null);
    assert.false(second.hasAttribute("aria-describedby"));
    assert.strictEqual(button.getAttribute("href"), FIRST);
  });

  test("matching tiles outside the community header keep their links", function (assert) {
    const { root, forum, outside } = createFixture();
    const button = addButton(forum);
    const example = addButton(outside);

    update(root, FIRST);

    assert.strictEqual(button.getAttribute("href"), ALL);
    assert.strictEqual(example.getAttribute("href"), FIRST);
    assert.false(example.classList.contains("is-active"));
  });
});
