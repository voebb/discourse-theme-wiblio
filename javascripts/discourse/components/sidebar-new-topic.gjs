import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { registerDestructor } from "@ember/destroyable";
import { fn } from "@ember/helper";
import { action } from "@ember/object";
import { scheduleOnce } from "@ember/runloop";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import Category from "discourse/models/category";
import DButton from "discourse/ui-kit/d-button";
import SelectTopicTypeModal from "discourse/plugins/zlb-topic-type-selection/discourse/components/select-topic-type-modal" with {
  discourseImport: "optional",
};

export default class SidebarNewTopic extends Component {
  @service communityCategoryService;
  @service composer;
  @service currentUser;
  @service modal;
  @service siteSettings;

  @tracked targets = [];

  constructor() {
    super(...arguments);
    // Section has no footer outlet; portals keep rendering owned by Ember.
    const observer = new MutationObserver(() => {
      scheduleOnce("afterRender", this, this.updateTargets);
    });
    observer.observe(document.body, { childList: true, subtree: true });
    registerDestructor(this, () => observer.disconnect());
    scheduleOnce("afterRender", this, this.updateTargets);
  }

  updateTargets() {
    if (this.isDestroying || this.isDestroyed) {
      return;
    }
    const elements = Array.from(
      document.querySelectorAll(
        '.sidebar-section[data-section-name="forum"], .sidebar-section[data-section-name="general-nav"]'
      )
    );
    if (
      elements.length !== this.targets.length ||
      elements.some((element, index) => element !== this.targets[index].element)
    ) {
      this.targets = elements.map((element) => ({
        element,
        name: element.dataset.sectionName,
      }));
    }
  }

  get sections() {
    if (!this.currentUser) {
      return [];
    }
    return this.targets
      .map((target) => ({
        ...target,
        category:
          target.name === "forum"
            ? this.communityCategoryService.communityCategory
            : Category.findById(this.siteSettings.zlb_community_nav_category),
      }))
      .filter(({ category }) => category?.canCreateTopic);
  }

  @action
  createTopic(category) {
    if (
      SelectTopicTypeModal &&
      this.siteSettings.zlb_topic_type_selection_enabled
    ) {
      return this.modal.show(SelectTopicTypeModal, {
        model: { category },
      });
    }

    return this.composer.openNewTopic({ category });
  }

  <template>
    {{#each this.sections key="element" as |section|}}
      {{#in-element section.element insertBefore=null}}
        <div class="w-sidebar-new-topic">
          <DButton
            @icon="plus"
            @label={{themePrefix "sidebar_new_topic"}}
            @action={{fn this.createTopic section.category}}
            class="btn-transparent w-sidebar-new-topic__button sidebar-row"
          />
        </div>
      {{/in-element}}
    {{/each}}
  </template>
}
