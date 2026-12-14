import Component from "@glimmer/component";
import { themePrefix } from "virtual:theme";
import { or } from "discourse/truth-helpers";
import formatDate from "discourse/ui-kit/helpers/d-format-date";
import icon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import TopicCardAvatar from "./topic-card-avatar";

function assignmentLabel({ name, isPost, postNumber }) {
  if (postNumber) {
    return i18n(themePrefix("assigned_to_numbered_post"), { name, postNumber });
  }

  return i18n(themePrefix(isPost ? "assigned_to_post" : "assigned_to_topic"), {
    name,
  });
}

export default class TopicCardActivity extends Component {
  get hasReplies() {
    return this.args.topic.replyCount > 0;
  }

  get replyUsers() {
    const topic = this.args.topic;
    const creatorId = topic.creator?.id;
    const users = (topic.posters || [])
      .map((poster) => poster.user)
      .filter((user) => user && user.id !== creatorId);
    const lastPoster = topic.lastPosterUser;

    if (lastPoster && !users.some((user) => user.id === lastPoster.id)) {
      users.push(lastPoster);
    }

    return users;
  }

  get assignments() {
    const topic = this.args.topic;
    const assignments = [];
    const topicAssignee =
      topic.assigned_to_user?.username || topic.assigned_to_group?.name;

    if (topicAssignee) {
      assignments.push({ id: "topic", name: topicAssignee });
    }

    for (const [postId, assignment] of Object.entries(
      topic.indirectly_assigned_to ?? {}
    )) {
      const assignee = assignment?.assigned_to;
      const name = assignee?.username || assignee?.name;

      if (name) {
        assignments.push({
          id: postId,
          name,
          isPost: true,
          postNumber: assignment.post_number,
        });
      }
    }

    return assignments;
  }

  <template>
    {{#let this.assignments as |assignments|}}
      {{#if (or this.hasReplies assignments.length)}}
        <div class="hc-topic-card__context">
          {{#if this.hasReplies}}
            {{#let this.replyUsers as |replyUsers|}}
              {{#if replyUsers.length}}
                <div class="hc-topic-card__reply-users">
                  {{#each replyUsers key="id" as |user|}}
                    <span
                      class="hc-topic-card__reply-user"
                      title={{user.username}}
                    >
                      <TopicCardAvatar @user={{user}} @imageSize="tiny" />
                    </span>
                  {{/each}}
                </div>
              {{/if}}
            {{/let}}
            <div class="hc-topic-card__last-reply">
              <span>{{i18n (themePrefix "replied")}}</span>
              <span class="hc-topic-card__time">
                {{formatDate @topic.bumpedAt leaveAgo="true"}}
              </span>
            </div>
          {{/if}}
          {{#each assignments key="id" as |assignment|}}
            <div class="hc-topic-card__assigned">
              {{icon "user-plus"}}
              <span class="sr-only">{{assignmentLabel assignment}}</span>
              <span
                aria-hidden="true"
                class="hc-topic-card__assigned-name"
              >{{assignment.name}}</span>
              {{#if assignment.postNumber}}
                <span
                  aria-hidden="true"
                  class="hc-topic-card__assigned-post"
                >#{{assignment.postNumber}}</span>
              {{/if}}
            </div>
          {{/each}}
        </div>
      {{/if}}
    {{/let}}
  </template>
}
