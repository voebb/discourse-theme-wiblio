import { click, fillIn, triggerKeyEvent, visit } from "@ember/test-helpers";
import { test } from "qunit";
import pretender, { response } from "discourse/tests/helpers/create-pretender";
import { acceptance } from "discourse/tests/helpers/qunit-helpers";
import { i18n } from "discourse-i18n";

async function composeTopic() {
  await visit("/latest");
  await click("#create-topic");
  await fillIn("#reply-title", "A topic to finish later");
  await fillIn(".d-editor-input", "This topic has not been published yet.");
}

acceptance("Wiblio | Topic draft confirmation", function (needs) {
  needs.user();
  needs.settings({ default_composer_category: 1, general_category_id: 1 });

  needs.pretender((server, helper) => {
    server.post("/drafts.json", () => helper.response({ draft_sequence: 1 }));
  });

  test("closing a topic offers a choice and continuing preserves its content", async function (assert) {
    await composeTopic();
    await click(".toggle-save-and-close");

    assert.dom(".wiblio-topic-draft-modal").exists("the choice is shown");
    await click(".wiblio-topic-draft-modal__continue");

    assert.dom(".wiblio-topic-draft-modal").doesNotExist("the dialog closes");
    assert
      .dom("#reply-title")
      .hasValue("A topic to finish later", "the title remains");
    assert
      .dom(".d-editor-input")
      .hasValue("This topic has not been published yet.", "the body remains");
  });

  test("Escape dismisses the choice without closing the editor", async function (assert) {
    await composeTopic();
    await click(".toggle-save-and-close");
    await triggerKeyEvent(".wiblio-topic-draft-modal", "keydown", "Escape");

    assert.dom(".wiblio-topic-draft-modal").doesNotExist("the dialog closes");
    assert
      .dom(".d-editor-input")
      .hasValue("This topic has not been published yet.", "the body remains");
  });

  test("saving persists the latest content before closing the editor", async function (assert) {
    await composeTopic();
    await click(".toggle-save-and-close");
    pretender.post("/drafts.json", (request) => {
      const params = new URLSearchParams(request.requestBody);
      const data = JSON.parse(params.get("data"));
      assert.strictEqual(
        data.title,
        "A topic to finish later",
        "the title is saved"
      );
      assert.strictEqual(
        data.reply,
        "This topic has not been published yet.",
        "the body is saved"
      );
      assert
        .dom(".d-editor-input")
        .exists("the editor stays open during the request");
      assert.step("saved");
      return response({ draft_sequence: 2 });
    });
    await click(".wiblio-topic-draft-modal__save");

    assert.verifySteps(["saved"], "the final save was requested");
    assert.dom(".wiblio-topic-draft-modal").doesNotExist("the dialog closes");
    assert.dom(".d-editor-input").doesNotExist("the editor closes");
  });

  test("discarding deletes the autosaved draft and closes the editor", async function (assert) {
    await composeTopic();
    await click(".toggle-save-and-close");
    pretender.delete("/drafts/:draft_key.json", (request) => {
      assert.true(
        request.url.includes("/drafts/new_topic_"),
        "the new topic draft is targeted"
      );
      assert.step("deleted");
      return response({});
    });
    await click(".wiblio-topic-draft-modal__discard");

    assert.verifySteps(["deleted"], "the existing draft is removed");
    assert.dom(".d-editor-input").doesNotExist("the editor closes");
  });

  test("a failed save keeps the content available for retry", async function (assert) {
    await composeTopic();
    await click(".toggle-save-and-close");
    pretender.post("/drafts.json", () =>
      response(500, { errors: ["Unavailable"] })
    );
    await click(".wiblio-topic-draft-modal__save");

    assert
      .dom(".wiblio-topic-draft-modal #modal-alert")
      .hasText(i18n("composer.drafts_offline"), "an error is shown");
    assert
      .dom(".wiblio-topic-draft-modal__save")
      .isEnabled("saving can be retried");
    assert
      .dom(".d-editor-input")
      .hasValue(
        "This topic has not been published yet.",
        "the content remains"
      );
    pretender.post("/drafts.json", () => response({ draft_sequence: 2 }));
    await click(".wiblio-topic-draft-modal__save");
    assert
      .dom(".d-editor-input")
      .doesNotExist("retrying the save closes the editor");
  });

  test("a failed deletion keeps the draft and editor available", async function (assert) {
    await composeTopic();
    await click(".toggle-save-and-close");
    pretender.delete("/drafts/:draft_key.json", () =>
      response(500, { errors: ["Unavailable"] })
    );
    await click(".wiblio-topic-draft-modal__discard");

    assert
      .dom(".wiblio-topic-draft-modal #modal-alert")
      .includesText("Unavailable", "the deletion error is shown");
    assert
      .dom(".d-editor-input")
      .hasValue(
        "This topic has not been published yet.",
        "the editor content remains"
      );
    await click(".wiblio-topic-draft-modal__continue");
  });

  test("the cancel button offers the same three choices", async function (assert) {
    await composeTopic();
    await click("#reply-control .discard-button");

    assert.dom(".wiblio-topic-draft-modal__save").exists("saving is offered");
    assert
      .dom(".wiblio-topic-draft-modal__discard")
      .exists("discarding is offered");
    await click(".wiblio-topic-draft-modal__continue");
  });

  test("an empty topic closes without asking", async function (assert) {
    await visit("/latest");
    await click("#create-topic");
    await click(".toggle-save-and-close");

    assert.dom(".wiblio-topic-draft-modal").doesNotExist("no choice is needed");
    assert.dom(".d-editor-input").doesNotExist("the empty editor closes");
  });

  test("replies keep the standard save and close behavior", async function (assert) {
    await visit("/t/internationalization-localization/280");
    await click("#topic-footer-buttons .btn.create");
    await fillIn(".d-editor-input", "A reply to finish later.");
    await click(".toggle-save-and-close");

    assert
      .dom(".wiblio-topic-draft-modal")
      .doesNotExist("replies do not prompt");
    assert.dom(".d-editor-input").doesNotExist("the reply editor closes");
  });
});
