import { iconElement } from "discourse/lib/icon-library";

const NATIVE_FORUM_LINK = ".qa-dashboard-forum > .w-community-card__link";
const FALLBACK_LINK = ".w-community-card-link";
const TOPIC_LIST = ".qa-dashboard-topic-list";
const TOPIC_LIST_CONTAINER = ".w-community-dashboard-topic-list";
const NATIVE_HEADING = ".w-community-dashboard-topic-list__heading";
const FALLBACK_HEADING = "w-dashboard-topic-list-heading";

function removeFallbackLink(link) {
  link.parentElement.classList.remove("w-community-card--overlay");
  link.remove();
}

function updateLink(card, { href, title }) {
  if (!card) {
    return;
  }

  const existing = card.querySelector(`:scope > ${FALLBACK_LINK}`);
  if (card.querySelector(":scope > .w-community-card__link")) {
    if (existing) {
      removeFallbackLink(existing);
    }
    return;
  }

  const link = existing ?? card.ownerDocument.createElement("a");
  card.classList.add("w-community-card--overlay");
  link.href = href;
  link.title = title;
  link.setAttribute("aria-label", title);

  if (!existing) {
    link.className = "w-community-card-link";
    link.append(iconElement("arrow-right"));
    card.append(link);
  }
}

function updateHeading(dashboard, title) {
  const container = dashboard.querySelector(TOPIC_LIST_CONTAINER);
  const list = container?.querySelector(TOPIC_LIST);
  const existing = container?.querySelector(`.${FALLBACK_HEADING}`);

  if (!list || container.querySelector(NATIVE_HEADING)) {
    existing?.remove();
    return;
  }

  const heading = existing ?? list.ownerDocument.createElement("h2");
  if (!existing) {
    heading.className = `${FALLBACK_HEADING} w-community-highlighted-title`;
  }
  if (heading.textContent !== title) {
    heading.textContent = title;
  }

  if (list.previousElementSibling !== heading) {
    list.before(heading);
  }
}

export default function observeLegacyCommunityDashboard(
  dashboard,
  { links, headingText }
) {
  const hasNativeLinks = () => dashboard.querySelector(NATIVE_FORUM_LINK);
  const removeFallback = () => {
    dashboard.querySelectorAll(FALLBACK_LINK).forEach(removeFallbackLink);
    dashboard.querySelector(`.${FALLBACK_HEADING}`)?.remove();
  };

  if (hasNativeLinks()) {
    removeFallback();
    return;
  }

  const refresh = () => {
    for (const link of links) {
      updateLink(dashboard.querySelector(link.selector), link);
    }
    updateHeading(dashboard, headingText);
  };

  refresh();
  const disconnect = () => {
    observer.disconnect();
    removeFallback();
  };
  const observer = new MutationObserver(() => {
    if (hasNativeLinks()) {
      disconnect();
      return;
    }
    refresh();
  });
  observer.observe(dashboard, { childList: true, subtree: true });

  return disconnect;
}
