import { themePrefix } from "virtual:theme";
import TopicLink from "discourse/components/topic-list/topic-link";
import icon from "discourse/ui-kit/helpers/d-icon";
import dReplaceEmoji from "discourse/ui-kit/helpers/d-replace-emoji";
import { i18n } from "discourse-i18n";

export default <template>
  <td
    class="w-community-card w-community-card--overlay w-dashboard-pinned-topic"
  >
    <div class="w-dashboard-pinned-topic__welcome">
      <span aria-hidden="true">{{dReplaceEmoji ":wave:"}}</span>
      <span class="w-dashboard-pinned-topic__welcome-label">{{i18n
          (themePrefix "dashboard_welcome")
        }}</span>
    </div>
    <h3 class="w-community-card__title">
      <TopicLink
        @topic={{@topic}}
        class="w-dashboard-pinned-topic__link raw-link raw-topic-link"
      >
        {{icon "arrow-right"}}
      </TopicLink>
    </h3>
  </td>
</template>
