# Extracted behavior components

On 2026-11-13 the new-topic draft confirmation and calendar event hover behavior
were extracted into two standalone Discourse theme components:

| Component                  | Local source                      | Dependency                            |
| -------------------------- | --------------------------------- | ------------------------------------- |
| `topic-draft-confirmation` | `themes/topic-draft-confirmation` | Discourse core                        |
| `calendar-event-hover`     | `themes/calendar-event-hover`     | `discourse-calendar` with post events |

Both packages contain `about.json` with `component: true`, an MIT license,
development lint configuration, a CI workflow, and browser tests. They can be
attached to Foundation or Wiblio independently. Disabling one component does not
disable the other feature.

## Upgrade and local installation

Install both components and attach them to Wiblio as part of the theme update.
Wiblio no longer contains the old implementations. Keep the removal and attachment
together to retain the existing behavior, and do not leave copies in the parent
theme after attaching the components.

For local development, run `discourse_theme watch .` in each component directory,
create a component, and attach it to Wiblio in the admin interface. For another
installation, upload a component archive via the theme/component admin interface
and attach it to the intended parent theme.

The new components are not published to remote repositories yet. Wiblio's
`about.json` therefore does not declare placeholder repository URLs. Once actual
repositories are published, their URLs can be added to `components`. Existing
installations still need their included components checked after updating.

The local Discourse instance has `topic-draft-confirmation` (ID 4) and
`calendar-event-hover` (ID 5) attached to Wiblio (ID 1). Existing attached
components were retained. These IDs are specific to this development instance.
Installation archives are generated under `tmp/theme-components/` at the
Discourse root:

- `topic-draft-confirmation.tar.gz`
- `calendar-event-hover.tar.gz`

These archives exclude Git metadata, `node_modules`, and local development
credentials. Rebuild them after changing component source files.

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

The CI workflows are prepared but have not run on a remote repository. The
existing MessageBus workaround and unrelated release findings remain separate.
