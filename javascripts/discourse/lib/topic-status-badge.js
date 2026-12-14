import { get } from "@ember/object";

export function getTopicStatusBadge(topic) {
  if (get(topic, "is_hot")) {
    return {
      icon: "fire",
      text: "topic_statuses.hot.title",
      className: "--hot",
    };
  }

  if (get(topic, "pinned")) {
    return {
      icon: "thumbtack",
      text: "topic_statuses.pinned.title",
      className: "--pinned",
    };
  }

  return null;
}
