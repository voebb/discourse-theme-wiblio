# Wiblio theme components

Discourse installs and attaches the Git repositories listed in Wiblio's
`about.json` on a fresh install. Each listed repository must be accessible to the
Discourse server and have a default branch with `component: true` in `about.json`.

| Component                                                                                     | Site prerequisite                                         |
| --------------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| [`wiblio-calendar-event-hover`](https://github.com/voebb/wiblio-calendar-event-hover)         | Post events in `discourse-events` or `discourse-calendar` |
| [`wiblio-chat-bubbles`](https://github.com/voebb/wiblio-chat-bubbles)                         | Discourse Chat                                            |
| [`wiblio-composer-improvements`](https://github.com/voebb/wiblio-composer-improvements)       |                                                           |
| [`wiblio-status-update`](https://github.com/voebb/wiblio-status-update)                       | `enable_user_status`                                      |
| [`wiblio-topic-draft-confirmation`](https://github.com/voebb/wiblio-topic-draft-confirmation) |                                                           |

## Upgrade and local installation

For existing Wiblio installations, check the included components in the admin
interface after updating and attach any that are missing. Keep the draft and
hover components attached to retain those features after updating the parent
theme. When switching previously imported components to their prefixed names,
update the existing installations or replace their attachments so each feature
is loaded once.

For local development, run `discourse_theme watch .` from the component
directory and select the installed component to update it in place. To install
a component without a remote repository, upload its archive via the admin
interface and attach it to Wiblio. Build the archive from the current source
without Git metadata, `node_modules`, or local credentials.

## Ownership

The draft component owns the pre-initializer, modal, English/German translations,
and draft acceptance tests. It uses standard Discourse buttons and modals; Wiblio
keeps its general styling. The current scope remains unfinished new topics.

The hover component owns only pointer behavior and listener cleanup. Wiblio keeps
`calendar-event-colors.js`, `stylesheets/templates/calendar.scss`, and shared
segmented-control styles. The calendar plugin continues to own event data,
permissions, preview rendering, and touch/keyboard interaction.

Composer and calendar internals still need compatibility testing after updates.
Extraction does not create a security boundary or change server permissions.

## Changed paths

Moved out of Wiblio:

- `javascripts/discourse/pre-initializers/topic-draft-confirmation.js`
- `javascripts/discourse/components/modal/topic-draft.gjs`
- `test/acceptance/topic-draft-confirmation-test.js`
- `javascripts/discourse/api-initializers/calendar-event-hover.js`

Updated in Wiblio:

- `locales/en.yml` and `locales/de.yml`: move draft translations to the component.
- `README.md`: point to the extracted features and installation instructions.
- `docs/architecture-review-2026-11-12.md`: record the completed extraction.
- `docs/theme-components.md`: document ownership and the installation transition.

Each new component contains these package files:

- `.github/workflows/discourse-theme.yml`
- `.gitignore`
- `.prettierignore`
- `.prettierrc.cjs`
- `.template-lintrc.cjs`
- `Gemfile`
- `LICENSE`
- `README.md`
- `about.json`
- `eslint.config.mjs`
- `package.json`
- `pnpm-lock.yaml`

The draft component additionally contains:

- `javascripts/discourse/pre-initializers/topic-draft-confirmation.js`
- `javascripts/discourse/components/modal/topic-draft.gjs`
- `locales/en.yml`
- `locales/de.yml`
- `test/acceptance/topic-draft-confirmation-test.js`

The hover component additionally contains:

- `javascripts/discourse/api-initializers/calendar-event-hover.js`
- `test/acceptance/calendar-event-hover-test.js`

## Validation on 2026-11-13

Tested against local core commit `3ab62a8397926ed934b667a5db06284c45b4c774`,
including existing local core changes. This is not a claim of compatibility with
an unmodified core checkout or every supported Discourse version.

- Draft component: 9/9 QUnit acceptance tests passed without Wiblio as a parent.
- Hover component: 2/2 QUnit acceptance tests passed without Wiblio as a parent,
  with the calendar plugin declared as its test dependency.
- Wiblio: 11/11 existing QUnit tests passed with the components attached locally.
- Additional Chromium pointer checks on the local Wiblio site passed: hover
  opening, pointer transfer into the popover, delayed dismissal, moving between
  events, keyboard opening, navigation cleanup, and touch opening. Event responses
  were intercepted with test fixtures; no events or posts were created. A
  temporary non-staff session was used, then revoked and its credential file
  removed. No uncaught browser errors were observed in this check.
- Both components' standalone `pnpm lint` commands passed, including ESLint,
  template lint, and formatting. The development dependencies use lockfiles.
- Core `bin/lint --fix` was also invoked. Its final ESLint invocation failed
  with `scopeManager.addGlobals is not a function`: the root ESLint 10 runner
  is incompatible with the components' ESLint 9 lint configuration. The scoped
  component checks above use their own pinned toolchain and pass. No core lint
  configuration was changed as part of this extraction.
