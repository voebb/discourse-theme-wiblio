import { cancel } from "@ember/runloop";
import { themePrefix } from "virtual:theme";
import { withPluginApi } from "discourse/lib/plugin-api";
import { i18n } from "discourse-i18n";
import TopicDraftModal from "../components/modal/topic-draft";

export default {
  name: "wiblio-topic-draft-confirmation",
  before: "inject-discourse-objects",

  initialize() {
    withPluginApi((api) => {
      const extension = (Superclass) =>
        class extends Superclass {
          get wiblioNeedsDraftConfirmation() {
            return (
              this.model?.creatingTopic &&
              this.model.anyDirty &&
              !this.model.disableDrafts
            );
          }

          saveAndCloseComposer() {
            if (this.wiblioNeedsDraftConfirmation) {
              return this.wiblioConfirmTopicDraft();
            }
            return super.saveAndCloseComposer(...arguments);
          }

          cancelComposer() {
            if (this.wiblioNeedsDraftConfirmation) {
              return this.wiblioConfirmTopicDraft();
            }
            return super.cancelComposer(...arguments);
          }

          wiblioConfirmTopicDraft() {
            if (this.wiblioDraftConfirmation) {
              return this.wiblioDraftConfirmation;
            }

            this.skipAutoSave = true;
            cancel(this._saveDraftDebounce);

            this.wiblioDraftConfirmation = this.modal
              .show(TopicDraftModal, {
                model: {
                  finish: async (save) => {
                    if (save) {
                      await this._saveDraftPromise;
                      if (!this.model.canSaveDraft) {
                        return i18n(themePrefix("topic_draft.save_failed"));
                      }

                      this._saveDraft();
                      await this._saveDraftPromise;
                      // saveDraft reports failures through draftStatus, not rejection.
                      if (this.model.draftStatus) {
                        return this.model.draftStatus;
                      }
                    } else {
                      await this.destroyDraft();
                    }

                    this.model.clearState();
                    this.close();
                    this.appEvents.trigger("composer:cancelled");
                  },
                },
              })
              .then((result) => result === true)
              .finally(() => {
                this.skipAutoSave = false;
                this.wiblioDraftConfirmation = null;
              });

            return this.wiblioDraftConfirmation;
          }
        };

      extension.pluginId = "wiblio-topic-draft-confirmation";
      api.modifyClass("service:composer", extension);
    });
  },
};
