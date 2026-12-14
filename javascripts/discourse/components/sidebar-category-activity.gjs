import Component from "@glimmer/component";
import { array } from "@ember/helper";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import { i18n } from "discourse-i18n";

class CategoryActivityBadge extends Component {
  @service wiblioSidebarActivity;

  activity = this.wiblioSidebarActivity.subscribe(this, this.args.categoryId);

  <template>
    {{#if this.activity.hasUpdates}}
      <span
        aria-label={{i18n (themePrefix "sidebar_category_activity")}}
        class="w-sidebar-category-activity"
        role="img"
        title={{i18n (themePrefix "sidebar_category_activity")}}
      ></span>
    {{/if}}
  </template>
}

const SidebarCategoryActivity = <template>
  {{#each (array @suffixArgs.categoryId) as |categoryId|}}
    <CategoryActivityBadge @categoryId={{categoryId}} />
  {{/each}}
</template>;

export default SidebarCategoryActivity;
