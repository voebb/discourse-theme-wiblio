import TopicLink from "discourse/components/topic-list/topic-link";
import icon from "discourse/ui-kit/helpers/d-icon";

export default <template>
  <td class="zlb-community-card w-community-card w-dashboard-pinned-topic">
    <h3 class="zlb-community-card__title">
      <TopicLink
        @topic={{@topic}}
        class="w-dashboard-pinned-topic__link raw-link raw-topic-link"
      >
        {{icon "arrow-right"}}
      </TopicLink>
    </h3>
  </td>
</template>
