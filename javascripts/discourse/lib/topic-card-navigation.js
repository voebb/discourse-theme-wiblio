import { wantsNewWindow } from "discourse/lib/intercept-click";
import isTopicCardContext from "./topic-card-context.js";

export default function handleTopicCardClick({ context, next }) {
  const { event, navigateToTopic, topic } = context;
  const target = event.target;

  if (
    !isTopicCardContext(context) ||
    event.defaultPrevented ||
    event.altKey ||
    event.button > 1 ||
    !target?.closest
  ) {
    return next();
  }

  if (
    target.closest(
      "a, button, input, select, textarea, label, summary, [contenteditable], [role='button'], [role='link'], [role='checkbox'], [role='switch']"
    )
  ) {
    return next();
  }

  const row = target.closest("tr");
  const topicLink = row?.querySelector("a.raw-topic-link");
  const href = topicLink?.href;
  if (!href) {
    return next();
  }

  // Delegating to the mobile row handler can also open the topic.
  const selection = window.getSelection();
  if (
    selection &&
    !selection.isCollapsed &&
    selection.containsNode(row, true)
  ) {
    return;
  }

  const openNewWindow =
    topicLink.target === "_blank" || wantsNewWindow(event, topicLink);
  event.preventDefault();
  event.stopPropagation();

  if (openNewWindow) {
    window.open(href, "_blank", "noopener,noreferrer");
    return;
  }

  return navigateToTopic(topic, href);
}
