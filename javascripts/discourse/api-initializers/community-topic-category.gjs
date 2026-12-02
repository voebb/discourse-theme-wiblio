import Component from "@glimmer/component";
import { hash } from "@ember/helper";
import { service } from "@ember/service";
import PluginOutlet from "discourse/components/plugin-outlet";
import lazyHash from "discourse/helpers/lazy-hash";
import topicFeaturedLink from "discourse/helpers/topic-featured-link";
import { apiInitializer } from "discourse/lib/api";
import Category from "discourse/models/category";
import { categoryLinkHTML } from "discourse/ui-kit/helpers/d-category-link";
import dDiscourseTags from "discourse/ui-kit/helpers/d-discourse-tags";

export default apiInitializer((api) => {
  if (!api.container.lookup("service:site-settings").zlb_community_enabled) {
    return;
  }

  class CommunityTopicCategory extends Component {
    static shouldRender(outletArgs) {
      const category = outletArgs.category ?? outletArgs.topic?.category;
      return (
        !outletArgs.topic?.isPrivateMessage &&
        category &&
        api.container
          .lookup("service:community-category-service")
          .communityCategoryIdForCategory(category)
      );
    }

    @service communityCategoryService;

    get category() {
      return (
        this.args.outletArgs.category ?? this.args.outletArgs.topic.category
      );
    }

    get communityCategory() {
      return Category.findById(
        this.communityCategoryService.communityCategoryIdForCategory(
          this.category
        )
      );
    }

    get subcategory() {
      return this.category.id !== this.communityCategory.id
        ? this.category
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

  class CommunityTopicMetadata extends Component {
    static shouldRender(outletArgs) {
      return CommunityTopicCategory.shouldRender(outletArgs);
    }

    @service siteSettings;

    <template>
      <div class="topic-category w-community-topic-category" ...attributes>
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
            @name="topic-category"
            @connectorTagName="div"
            @outletArgs={{lazyHash
              topic=@outletArgs.topic
              category=@outletArgs.topic.category
            }}
          />
        </span>
      </div>
    </template>
  }

  api.renderInOutlet("topic-category-wrapper", CommunityTopicMetadata);
  api.renderInOutlet("header-categories-wrapper", CommunityTopicCategory);
});
