import { module, test } from "qunit";
import observeLegacyCommunityDashboard from "../../discourse/lib/community-dashboard.js";

const LINK = ".w-community-card-link";
const HEADING = ".w-dashboard-topic-list-heading";
const NATIVE = ".w-community-card__link";
const FORUM = ".qa-dashboard-forum";
const LIST = ".qa-dashboard-topic-list";
const FORUM_HREF = "/forum/c/42";

const options = {
  links: [
    { selector: FORUM, href: FORUM_HREF, title: "Forum" },
    {
      selector: ".w-community-upcoming-events .w-community-card",
      href: "/forum/zlb-community/c/42/calendar",
      title: "Calendar",
    },
  ],
  headingText: "Community topics",
};

function createDashboard() {
  const page = document.createElement("main");
  page.innerHTML = `
    <aside class="qa-dashboard-forum"><a class="w-community-card__link"></a></aside>
    <div class="w-community-grid--dashboard">
      <article class="qa-dashboard-forum"><a class="subcategory" href="/forum/c/43">Subcategory</a></article>
      <section class="w-community-upcoming-events"><article class="w-community-card"></article></section>
      <section class="w-community-dashboard-topic-list"><div class="qa-dashboard-topic-list"></div></section>
    </div>
  `;
  return page.querySelector(".w-community-grid--dashboard");
}

function addNativeForumLink(dashboard) {
  const link = document.createElement("a");
  link.className = "w-community-card__link";
  link.href = FORUM_HREF;
  dashboard.querySelector(FORUM).append(link);
  return link;
}

module("Wiblio | Legacy community dashboard", function () {
  test("recreated legacy cards and topic lists get their own elements", async function (assert) {
    const dashboard = createDashboard();
    const disconnect = observeLegacyCommunityDashboard(dashboard, options);

    try {
      assert.strictEqual(dashboard.querySelectorAll(LINK).length, 2);
      assert.strictEqual(
        dashboard.querySelector(FORUM + " > " + LINK).getAttribute("href"),
        FORUM_HREF
      );
      assert.strictEqual(
        dashboard.querySelector(".subcategory").getAttribute("href"),
        "/forum/c/43"
      );
      assert.true(
        dashboard.querySelector(LIST).previousElementSibling.matches(HEADING)
      );

      const replacementCard = document.createElement("article");
      replacementCard.className = "qa-dashboard-forum";
      dashboard.querySelector(FORUM).replaceWith(replacementCard);
      dashboard.querySelector(LIST).remove();
      await Promise.resolve();

      assert.strictEqual(
        replacementCard.querySelector(LINK).getAttribute("href"),
        FORUM_HREF
      );
      assert.strictEqual(dashboard.querySelector(HEADING), null);

      const container = dashboard.querySelector(
        ".w-community-dashboard-topic-list"
      );
      const wrapper = container.appendChild(document.createElement("div"));
      const refreshedList = wrapper.appendChild(document.createElement("div"));
      refreshedList.className = "qa-dashboard-topic-list";
      await Promise.resolve();

      assert.strictEqual(
        refreshedList.previousElementSibling.textContent,
        "Community topics"
      );
      assert.strictEqual(dashboard.querySelectorAll(HEADING).length, 1);
    } finally {
      disconnect();
    }
  });

  test("disconnect releases only the generated links and heading", function (assert) {
    const dashboard = createDashboard();
    const disconnect = observeLegacyCommunityDashboard(dashboard, options);
    disconnect();
    assert.strictEqual(dashboard.querySelector(LINK), null);
    assert.strictEqual(dashboard.querySelector(HEADING), null);
    assert.strictEqual(
      dashboard.querySelector(".w-community-card--overlay"),
      null
    );
    assert.ok(
      dashboard.querySelector(".w-community-upcoming-events .w-community-card")
    );
    assert.ok(dashboard.querySelector(".subcategory"));
  });

  test("a native dashboard needs no fallback observer", function (assert) {
    const dashboard = createDashboard();
    const nativeLink = addNativeForumLink(dashboard);

    assert.strictEqual(
      observeLegacyCommunityDashboard(dashboard, options),
      undefined
    );
    assert.strictEqual(dashboard.querySelector(NATIVE), nativeLink);
    assert.strictEqual(dashboard.querySelector(LINK), null);
    assert.strictEqual(dashboard.querySelector(HEADING), null);
  });

  test("native rendering takes over and clears existing fallback elements", async function (assert) {
    const dashboard = createDashboard();
    const disconnect = observeLegacyCommunityDashboard(dashboard, options);

    try {
      assert.ok(dashboard.querySelector(LINK));
      assert.ok(dashboard.querySelector(HEADING));

      const nativeLink = addNativeForumLink(dashboard);
      await Promise.resolve();

      assert.strictEqual(dashboard.querySelector(NATIVE), nativeLink);
      assert.strictEqual(dashboard.querySelector(LINK), null);
      assert.strictEqual(dashboard.querySelector(HEADING), null);

      nativeLink.remove();
      await Promise.resolve();
      assert.strictEqual(
        dashboard.querySelector(LINK),
        null,
        "the fallback observer disconnected"
      );
    } finally {
      disconnect();
    }
  });
});
