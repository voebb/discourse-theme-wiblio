import Component from "@glimmer/component";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { themePrefix } from "virtual:theme";
import PluginOutlet from "discourse/components/plugin-outlet";
import NewRepliesDot from "discourse/components/topic-list/new-replies-dot";
import TopicExcerpt from "discourse/components/topic-list/topic-excerpt";
import TopicLink from "discourse/components/topic-list/topic-link";
import UnreadIndicator from "discourse/components/topic-list/unread-indicator";
import TopicPostBadges from "discourse/components/topic-post-badges";
import TopicStatus from "discourse/components/topic-status";
import lazyHash from "discourse/helpers/lazy-hash";
import topicFeaturedLink from "discourse/helpers/topic-featured-link";
import { shortDateNoYear } from "discourse/lib/formatter";
import { categoryLinkHTML } from "discourse/ui-kit/helpers/d-category-link";
import discourseTags from "discourse/ui-kit/helpers/d-discourse-tags";
import icon from "discourse/ui-kit/helpers/d-icon";
import number from "discourse/ui-kit/helpers/d-number";
import { i18n } from "discourse-i18n";
import TopicCardActivity from "./topic-card-activity";
import TopicCardAvatar from "./topic-card-avatar";
import TopicCardStatus from "./topic-card-status";

export default class HighContextTopicCard extends Component {
  get hasVotes() {
    return this.args.topic.can_vote && this.args.topic.vote_count > 0;
  }

  get voteCountLabel() {
    return i18n(themePrefix("vote_count"), {
      count: this.args.topic.vote_count,
    });
  }

  get hasTags() {
    return this.args.topic.tags?.length > 0;
  }

  get hasReplies() {
    return this.args.topic.replyCount > 0;
  }

  get hasLikes() {
    return this.args.topic.like_count > 0;
  }

  get replyCountLabel() {
    return i18n(themePrefix("reply_count"), {
      count: this.args.topic.replyCount,
    });
  }

  get likeCountLabel() {
    return i18n(themePrefix("like_count"), {
      count: this.args.topic.like_count,
    });
  }

  get hasExcerpt() {
    return (
      !this.args.hideExcerpt &&
      (this.args.topic.excerpt || this.args.topic.hasExcerpt)
    );
  }

  get topicCreator() {
    return this.args.topic.creator;
  }

  get topicTimestamp() {
    return shortDateNoYear(new Date(this.args.topic.created_at));
  }

  @action
  onTitleFocus(event) {
    event.target.closest(".topic-list-item").classList.add("selected");
  }

  @action
  onTitleBlur(event) {
    event.target.closest(".topic-list-item").classList.remove("selected");
  }

  <template>
    <td class="hc-topic-card">
      <div class="hc-topic-card__header">
        <div class="hc-topic-card__op">
          <div class="hc-topic-card__avatar">
            <TopicCardAvatar @user={{this.topicCreator}} @imageSize="medium" />
          </div>
          <div class="hc-topic-card__op-info">
            <span class="hc-topic-card__op-timestamp">
              {{i18n (themePrefix "posted")}}
              {{this.topicTimestamp}}
            </span>
            {{#if this.topicCreator.username}}
              <span class="hc-topic-card__op-name">
                {{i18n
                  (themePrefix "by_username")
                  username=this.topicCreator.username
                }}
              </span>
            {{/if}}
          </div>

        </div>
        <TopicCardStatus @topic={{@topic}} />
      </div>

      <div class="hc-topic-card__content">
        <div class="hc-topic-card__title">
          <TopicStatus @topic={{@topic}} @context="topic-list" />
          <TopicLink
            {{on "focus" this.onTitleFocus}}
            {{on "blur" this.onTitleBlur}}
            @topic={{@topic}}
            class="hc-topic-card__title raw-link raw-topic-link"
          />
          {{~#if @topic.featured_link~}}
            &nbsp;{{topicFeaturedLink @topic}}
          {{~/if~}}
          <PluginOutlet
            @name="topic-list-after-title"
            @outletArgs={{lazyHash topic=@topic}}
          />
          <UnreadIndicator @topic={{@topic}} />
          {{#if @topic.is_nested_view}}
            {{#if @topic.has_new_replies}}
              <NewRepliesDot @topic={{@topic}} />
            {{/if}}
          {{else if @showTopicPostBadges}}
            <TopicPostBadges
              @unreadPosts={{@topic.unread_posts}}
              @unseen={{@topic.unseen}}
              @url={{@topic.lastUnreadUrl}}
            />
          {{/if}}
        </div>

        {{#if this.hasExcerpt}}
          <TopicExcerpt @topic={{@topic}} class="hc-topic-card__excerpt" />
        {{/if}}
      </div>

      <TopicCardActivity @topic={{@topic}} />

      <div class="hc-topic-card__footer">
        <div class="hc-topic-card__category-tags">
          {{#unless @hideCategory}}
            <div class="hc-topic-card__category">
              {{categoryLinkHTML @topic.category}}
            </div>
          {{/unless}}

          {{#if this.hasTags}}
            {{discourseTags @topic mode="list" className="hc-topic-card__tags"}}
          {{/if}}
        </div>

        <div class="hc-topic-card__stats">
          {{#if this.hasVotes}}
            <span
              class="hc-topic-card__votes"
              aria-label={{this.voteCountLabel}}
              title={{this.voteCountLabel}}
            >
              {{icon "check-to-slot" skipTitle=true}}
              <span class="hc-topic-card__votes-count">{{number
                  @topic.vote_count
                }}</span>
            </span>
          {{/if}}

          {{#if this.hasReplies}}
            <span
              class="hc-topic-card__replies"
              aria-label={{this.replyCountLabel}}
              title={{this.replyCountLabel}}
            >
              {{icon "reply" skipTitle=true}}
              <span class="hc-topic-card__count">{{number
                  @topic.replyCount
                }}</span>
            </span>
          {{/if}}

          {{#if this.hasLikes}}
            <span
              class="hc-topic-card__likes"
              aria-label={{this.likeCountLabel}}
              title={{this.likeCountLabel}}
            >
              {{icon "heart" skipTitle=true}}
              <span class="hc-topic-card__count">{{number
                  @topic.like_count
                }}</span>
            </span>
          {{/if}}
        </div>
      </div>
    </td>
  </template>
}
