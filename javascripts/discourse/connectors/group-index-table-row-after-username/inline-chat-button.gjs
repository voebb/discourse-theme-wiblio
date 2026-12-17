import Component from "@glimmer/component";
import { action } from "@ember/object";
import { getOwner } from "@ember/owner";
import { service } from "@ember/service";
import { popupAjaxError } from "discourse/lib/ajax-error";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";

export default class InlineChatButton extends Component {
  @service router;

  get canMessage() {
    return (
      this.args.outletArgs.member?.username && this.#chat?.userCanDirectMessage
    );
  }

  get label() {
    return i18n("chat.placeholder_users", {
      commaSeparatedNames: this.args.outletArgs.member.username,
    });
  }

  get #chat() {
    return getOwner(this).lookup("service:chat");
  }

  @action
  async openChat() {
    if (!this.canMessage) {
      return;
    }
    try {
      const channel = await this.#chat.upsertDmChannel({
        usernames: [this.args.outletArgs.member.username],
      });
      if (channel && !this.isDestroying) {
        this.router.transitionTo("chat.channel", ...channel.routeModels);
      }
    } catch (error) {
      popupAjaxError(error);
    }
  }

  <template>
    {{#unless @outletArgs.member.last_posted_at}}
      <div class="directory-table__cell directory-table__cell--last-posted">
        <span class="directory-table__label">{{i18n "last_post"}}</span>
        <span class="directory-table__value">-</span>
      </div>
    {{/unless}}
    {{#unless @outletArgs.member.last_seen_at}}
      <div class="directory-table__cell directory-table__cell--last-seen">
        <span class="directory-table__label">{{i18n "last_seen"}}</span>
        <span class="directory-table__value">-</span>
      </div>
    {{/unless}}
    {{#if this.canMessage}}
      <DButton
        class="btn-default chat-direct-message-btn"
        @action={{this.openChat}}
        @icon="d-chat"
        @translatedAriaLabel={{this.label}}
        @translatedTitle={{this.label}}
      />
    {{/if}}
  </template>
}
