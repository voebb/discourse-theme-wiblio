import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { fn } from "@ember/helper";
import { action } from "@ember/object";
import { scheduleOnce } from "@ember/runloop";
import { service } from "@ember/service";
import { modifier } from "ember-modifier";
import { themePrefix } from "virtual:theme";
import { applyBehaviorTransformer } from "discourse/lib/transformer";
import Category from "discourse/models/category";
import DButton from "discourse/ui-kit/d-button";

const SECTION_SELECTOR =
  '.sidebar-section[data-section-name="forum"], .sidebar-section[data-section-name="general-nav"]';

function includesSection(nodes) {
  for (const node of nodes) {
    if (
      node.matches?.(SECTION_SELECTOR) ||
      node.querySelector?.(SECTION_SELECTOR)
    ) {
      return true;
    }
  }
  return false;
}

// The outlet sits inside each desktop or mobile sidebar, outside its sections.
const observeSections = modifier((element, [updateTargets]) => {
  const sidebar = element.closest(
    ".sidebar-container, .sidebar-hamburger-dropdown"
  );
  if (!sidebar) {
    return;
  }

  const scheduleUpdate = () =>
    scheduleOnce("afterRender", null, updateTargets, sidebar);
  const observer = new MutationObserver((changes) => {
    if (
      changes.some(
        ({ type, addedNodes, removedNodes }) =>
          type === "attributes" ||
          includesSection(addedNodes) ||
          includesSection(removedNodes)
      )
    ) {
      scheduleUpdate();
    }
  });
  observer.observe(sidebar, {
    childList: true,
    subtree: true,
    attributeFilter: ["data-section-name"],
  });
  scheduleUpdate();

  return () => observer.disconnect();
});

export default class SidebarNewTopic extends Component {
  @service communityCategoryService;
  @service composer;
  @service currentUser;
  @service siteSettings;

  @tracked targets = [];

  @action
  updateTargets(sidebar) {
    if (this.isDestroying || this.isDestroyed) {
      return;
    }
    const elements = Array.from(sidebar.querySelectorAll(SECTION_SELECTOR));
    if (
      elements.length !== this.targets.length ||
      elements.some(
        (element, index) =>
          element !== this.targets[index].element ||
          element.dataset.sectionName !== this.targets[index].name
      )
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
    return applyBehaviorTransformer(
      "create-topic-button-click",
      () => this.composer.openNewTopic({ category }),
      { category }
    );
  }

  <template>
    {{#if this.currentUser}}
      <span hidden {{observeSections this.updateTargets}}></span>
    {{/if}}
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
