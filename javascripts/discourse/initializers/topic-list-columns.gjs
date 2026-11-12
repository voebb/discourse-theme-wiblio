import HeaderTopicCell from "discourse/components/topic-list/header/topic-cell";
import { withPluginApi } from "discourse/lib/plugin-api";
import DashboardPinnedTopicCard from "../components/card/dashboard-pinned-topic-card";
import HighContextTopicCard from "../components/card/high-context-topic-card";
import isTopicCardContext from "../lib/topic-card-context";

function highContextCard(listContext) {
  const hideExcerpt = listContext === "zlb-community-dashboard-topic-list";

  return <template>
    <HighContextTopicCard
      @topic={{@topic}}
      @hideCategory={{@hideCategory}}
      @hideExcerpt={{hideExcerpt}}
      @bulkSelectEnabled={{@bulkSelectEnabled}}
      @isSelected={{@isSelected}}
      @onBulkSelectToggle={{@onBulkSelectToggle}}
    />
  </template>;
}

export default {
  name: "topic-list-customizations",

  initialize() {
    function applyHighContextLayout(columns, item) {
      columns.delete("topic");
      columns.delete("posters");
      columns.delete("replies");
      columns.delete("views");
      columns.delete("activity");
      columns.add("high-context-card", {
        header: HeaderTopicCell,
        item,
      });
    }

    withPluginApi((api) => {
      api.registerValueTransformer(
        "topic-list-class",
        ({ value: classes, context }) => {
          if (isTopicCardContext(context)) {
            classes.push("--d-topic-cards");
          }
          return classes;
        }
      );

      api.registerValueTransformer(
        "topic-list-columns",
        ({ value: columns, context }) => {
          if (isTopicCardContext(context)) {
            applyHighContextLayout(
              columns,
              context.listContext === "zlb-community-dashboard-pinned-topic"
                ? DashboardPinnedTopicCard
                : highContextCard(context.listContext)
            );
          }
          return columns;
        }
      );

      api.registerValueTransformer(
        "topic-list-item-class",
        ({ value: classes, context }) => {
          if (!isTopicCardContext(context)) {
            return classes;
          }

          if (context.listContext === "zlb-community-dashboard-pinned-topic") {
            classes.push("--dashboard-pinned");
            return classes;
          }

          classes.push("--high-context");

          if (context.topic.replyCount) {
            classes.push("--has-replies");
          }

          if (
            context.topic.is_hot ||
            context.topic.pinned ||
            context.topic.pinned_globally
          ) {
            classes.push("--has-status-card");
          }

          return classes;
        }
      );

      api.registerValueTransformer(
        "topic-list-item-mobile-layout",
        ({ value, context }) => (isTopicCardContext(context) ? false : value)
      );

      api.registerBehaviorTransformer(
        "topic-list-item-click",
        ({ context, next }) => {
          const { event } = context;

          if (!isTopicCardContext(context)) {
            return next();
          }

          if (
            (event.target.closest("a, button, input") &&
              !event.target.closest(".topic-excerpt")) ||
            event.target.closest(".topic-excerpt-more")
          ) {
            return next();
          }

          event.preventDefault();
          event.stopPropagation();

          const topicLink = event.target
            .closest("tr")
            .querySelector("a.raw-topic-link");

          if (event.button === 1) {
            // click events with button=1 can't naturally trigger browser navigation
            window.open(topicLink.href, "_blank", "noopener,noreferrer");
            return;
          }

          topicLink.dispatchEvent(
            new MouseEvent("click", {
              ctrlKey: event.ctrlKey,
              metaKey: event.metaKey,
              shiftKey: event.shiftKey,
              button: event.button,
              which: event.which,
              bubbles: true,
              cancelable: true,
            })
          );
        }
      );
    });
  },
};
