import Component from "@glimmer/component";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import concatClass from "discourse/ui-kit/helpers/d-concat-class";
import icon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { getTopicStatusBadge } from "../../lib/topic-status-badge";

export default class TopicCardStatus extends Component {
  @service capabilities;

  get hasSolved() {
    return (
      this.args.topic.has_accepted_answer || this.args.topic.accepted_answer
    );
  }

  get statusBadge() {
    return getTopicStatusBadge(this.args.topic);
  }

  get labelClass() {
    return concatClass(
      "hc-topic-card__status-text",
      this.capabilities.viewport.sm ? null : "sr-only"
    );
  }

  <template>
    <div class="hc-topic-card__status-tags">
      {{#if this.hasSolved}}
        <span class="hc-topic-card__status --solved">
          <span class={{this.labelClass}}>{{i18n (themePrefix "solved")}}</span>
          {{icon "square-check"}}
        </span>
      {{/if}}

      {{#let this.statusBadge as |status|}}
        {{#if status}}
          <span class={{concatClass "hc-topic-card__status" status.className}}>
            {{icon status.icon}}
            <span class={{this.labelClass}}>{{i18n status.text}}</span>
          </span>
        {{/if}}
      {{/let}}
    </div>
  </template>
}
