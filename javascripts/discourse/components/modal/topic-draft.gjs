import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { fn } from "@ember/helper";
import { action } from "@ember/object";
import { themePrefix } from "virtual:theme";
import { extractError } from "discourse/lib/ajax-error";
import { not } from "discourse/truth-helpers";
import DButton from "discourse/ui-kit/d-button";
import DModal from "discourse/ui-kit/d-modal";
import { i18n } from "discourse-i18n";

export default class TopicDraftModal extends Component {
  @tracked busy = false;
  @tracked error;

  @action
  async finish(save) {
    if (this.busy) {
      return;
    }

    this.busy = true;
    this.error = null;
    try {
      this.error = await this.args.model.finish(save);
      if (!this.error) {
        this.args.closeModal(true);
      }
    } catch (error) {
      this.error = error
        ? extractError(error)
        : i18n(themePrefix("topic_draft.save_failed"));
    } finally {
      this.busy = false;
    }
  }

  <template>
    <DModal
      @title={{i18n (themePrefix "topic_draft.title")}}
      @closeModal={{@closeModal}}
      @dismissable={{not this.busy}}
      @submitOnEnter={{false}}
      @flash={{this.error}}
      @flashType="error"
      class="wiblio-topic-draft-modal --stacked"
    >
      <:body>
        <p>{{i18n (themePrefix "topic_draft.message")}}</p>
      </:body>
      <:footer>
        <DButton
          @label={{themePrefix "topic_draft.save"}}
          @action={{fn this.finish true}}
          @disabled={{this.busy}}
          class="btn-primary wiblio-topic-draft-modal__save"
        />
        <DButton
          @label={{themePrefix "topic_draft.discard"}}
          @action={{fn this.finish false}}
          @disabled={{this.busy}}
          class="btn-danger wiblio-topic-draft-modal__discard"
        />
        <DButton
          @label={{themePrefix "topic_draft.continue"}}
          @action={{@closeModal}}
          @disabled={{this.busy}}
          class="btn-transparent wiblio-topic-draft-modal__continue"
        />
      </:footer>
    </DModal>
  </template>
}
