import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { registerDestructor } from "@ember/destroyable";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import { i18n } from "discourse-i18n";

export default class SidebarCategoryActivity extends Component {
  @service currentUser;
  @service topicTrackingState;

  @tracked hasUpdates = false;

  constructor() {
    super(...arguments);

    if (!this.currentUser) {
      return;
    }

    this.refresh();
    const callbackId = this.topicTrackingState.onStateChange(() =>
      this.refresh()
    );
    registerDestructor(this, () =>
      this.topicTrackingState.offStateChange(callbackId)
    );
  }

  refresh() {
    this.hasUpdates =
      this.topicTrackingState.countNewAndUnread({
        categoryId: this.args.suffixArgs.categoryId,
      }) > 0;
  }

  <template>
    {{#if this.hasUpdates}}
      <span
        class="w-sidebar-category-activity"
        role="img"
        aria-label={{i18n (themePrefix "sidebar_category_activity")}}
        title={{i18n (themePrefix "sidebar_category_activity")}}
      ></span>
    {{/if}}
  </template>
}
