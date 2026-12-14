import Component from "@glimmer/component";
// eslint-disable-next-line ember/no-classic-components -- Detect Core releases with the legacy wrapper.
import ClassicComponent from "@ember/component";
import { hash } from "@ember/helper";
import { service } from "@ember/service";
import PluginOutlet from "discourse/components/plugin-outlet";
import TopicCategory from "discourse/components/topic-category";
import lazyHash from "discourse/helpers/lazy-hash";
import topicFeaturedLink from "discourse/helpers/topic-featured-link";
import { apiInitializer } from "discourse/lib/api";
import { categoryLinkHTML } from "discourse/ui-kit/helpers/d-category-link";
import dDiscourseTags from "discourse/ui-kit/helpers/d-discourse-tags";
import resolveCommunityCategory from "../lib/community-category-context.js";

export const hasCategoryLinkOutlet = !(
  TopicCategory.prototype instanceof ClassicComponent
);

export default apiInitializer((api) => {
  const siteSettings = api.container.lookup("service:site-settings");

  function resolveCategory({ category, topic }) {
    if (topic?.isPrivateMessage) {
      return null;
    }

    return resolveCommunityCategory({
      category: category ?? topic?.category,
      enabled: siteSettings.zlb_community_enabled,
      communityCategoryService: api.container.lookup(
        "service:community-category-service"
      ),
    });
  }

  class CommunityTopicCategory extends Component {
    static shouldRender(outletArgs) {
      return Boolean(resolveCategory(outletArgs));
    }

    get communityCategory() {
      return resolveCategory(this.args.outletArgs);
    }

    get subcategory() {
      const { category, topic } = this.args.outletArgs;
      const currentCategory = category ?? topic?.category;
      const communityCategory = this.communityCategory;
      return communityCategory && currentCategory?.id !== communityCategory.id
        ? currentCategory
        : null;
    }

    <template>
      {{categoryLinkHTML
        this.communityCategory
        (hash hideParent=true extraClasses="w-community-topic-category__badge")
      }}
      {{#if this.subcategory}}
        {{categoryLinkHTML
          this.subcategory
          (hash
            hideParent=true extraClasses="w-community-topic-category__badge"
          )
        }}
      {{/if}}
    </template>
  }

  if (!hasCategoryLinkOutlet) {
    // The classic Core component has only the outer metadata wrapper.
    class LegacyCommunityTopicMetadata extends Component {
      static shouldRender(outletArgs) {
        return CommunityTopicCategory.shouldRender(outletArgs);
      }

      @service siteSettings;

      <template>
        <div class="topic-category" ...attributes>
          <CommunityTopicCategory @outletArgs={{@outletArgs}} />
          <div class="topic-header-extra">
            {{#if this.siteSettings.tagging_enabled}}
              <div class="list-tags">
                {{dDiscourseTags
                  @outletArgs.topic
                  mode="list"
                  tags=@outletArgs.topic.tags
                }}
              </div>
            {{/if}}
            {{#if this.siteSettings.topic_featured_link_enabled}}
              {{topicFeaturedLink @outletArgs.topic}}
            {{/if}}
          </div>
          <span>
            <PluginOutlet
              @connectorTagName="div"
              @name="topic-category"
              @outletArgs={{lazyHash
                topic=@outletArgs.topic
                category=@outletArgs.topic.category
              }}
            />
          </span>
        </div>
      </template>
    }

    api.renderInOutlet("topic-category-wrapper", LegacyCommunityTopicMetadata);
  } else {
    api.renderInOutlet("topic-category-link-wrapper", CommunityTopicCategory);
  }

  api.renderInOutlet("header-categories-wrapper", CommunityTopicCategory);
});
