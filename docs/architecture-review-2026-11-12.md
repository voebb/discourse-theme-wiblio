# Wiblio architecture and security review

Source review: 2026-11-12, local working tree including uncommitted changes.
This assessment does not include a browser run, permission regression test,
dependency vulnerability scan, or a complete security audit of zlb-community.

## Size and ownership

The inspected theme contains approximately 3,700 source lines in `stylesheets/`
and 1,800 in `javascripts/`. These counts exclude the separate chat component
and do not measure compiled CSS size, compressed downloads, or runtime cost.
The source size alone does not justify introducing a plugin.

| Responsibility                                                                                                        | Recommended owner                                                     |
| --------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| Design tokens, typography, buttons, segmented controls, responsive layout, topic-card presentation, palette selection | Wiblio theme                                                          |
| Optional community navigation, breadcrumbs, and card interactions reused with other themes                            | A theme component, if independent installation and testing are useful |
| Draft confirmation                                                                                                    | A separate component if optional; a plugin if required across themes  |
| New server endpoints, persistence, and permission rules                                                               | A plugin, preferably the existing feature owner                       |
| MessageBus initialization-order workaround                                                                            | Track against core compatibility and remove once unnecessary          |

Theme components support frontend behavior as well as appearance; JavaScript
does not inherently require a plugin. See the official
[theme development guide](https://github.com/discourse/discourse/blob/main/docs/developer-guides/docs/05-themes-components/01-developing-themes.md).
A frontend-only plugin can be appropriate for behavior that must apply across
all themes. Moving unchanged code into either package does not stabilize its
dependencies on core internals or plugin markup.

## Maintenance findings

- `pre-initializers/topic-draft-confirmation.js` changes the composer service and
  uses `_saveDraft`, `_saveDraftPromise`, and `_saveDraftDebounce`. This affects
  saving and discarding user content. Existing acceptance tests cover basic
  save, discard, retry, dismiss, and reply behavior, but were not run for this
  review. Compatibility with composer changes needs focused validation.
- `pre-initializers/message-bus-startup.js` stops the shared MessageBus service
  before normal initialization. It is a core startup workaround rather than a
  visual concern. Reproduce the original issue on supported core versions and
  verify polling and message delivery before changing or removing it.
- `initializers/general-nav-header.js` replaces entries in `customPanels`.
  `api-initializers/community-card-links.js` and `active-forum-category.js`
  augment plugin markup because the required outlets are absent. Prefer stable
  extension points when available; a companion plugin with the same operations
  would retain this coupling.
- `api-initializers/calendar-event-colors.js` observes added nodes and style
  attributes throughout `#main-outlet` on every page. Consider limiting it to
  calendar contexts and the calendar root. Runtime cost was not measured.
- The `lint:css`, `lint:css:fix`, and Prettier scripts in `package.json` omit
  `stylesheets/` from their SCSS globs. These scripts therefore miss the main
  stylesheet directory. This finding does not establish what the reusable CI
  workflow or an explicit core `bin/lint` invocation checks.

## Security findings

No obvious custom `innerHTML`, `eval`, or `htmlSafe` sinks were found in the
theme JavaScript scan. Reviewed components use core rendering helpers;
`general-nav-header.js` escapes the logo URLs inserted into its HTML string.
This is limited source evidence, not a guarantee of XSS safety. Theme JavaScript
is trusted application code; splitting it into components does not sandbox it.
Permissions and confidential data filtering must be enforced by the server.

One adjacent backend finding warrants a targeted permission test:

- `plugins/zlb-community/app/controllers/zlb_community/dashboard_controller.rb`,
  `serialize_subcategories`, queries children of the community category without
  applying `Category.secured(guardian)` or an equivalent visibility filter.
- The base controller checks community membership and visibility of the parent
  category. `ApplicationController#serialize_data` passes the guardian as scope
  but does not filter the collection. The reviewed category serializers do not
  remove invisible category objects either.
- If an otherwise accessible community contains a child category restricted to
  another group and that child falls within the nine selected results, the
  response can include its metadata, including its name and description. This
  does not establish access to its protected posts, and no live reproduction
  was performed.
- Add a regression test with a community member lacking access to a restricted
  child category, and require that child's absence from the dashboard response.
  Enforce visibility before ordering and limiting the query in the plugin;
  hiding the category in the theme cannot protect the response data.

## Recommended order

1. Validate and address the restricted-subcategory response in zlb-community.
2. Include `stylesheets/` in the theme's local lint and formatting scripts.
3. Establish supported core versions and checks for draft handling and MessageBus.
4. Extract optional frontend behavior only where independent reuse or disabling
   provides a clear benefit; keep Wiblio presentation in the theme.

This review changes documentation only. It does not approve a release or claim
that existing CI, browser checks, or security regression tests passed.

## Follow-up: component candidates, 2026-11-13

The draft confirmation and calendar event hover behavior have been extracted into
two separate theme components: `themes/wiblio-topic-draft-confirmation` and
`themes/wiblio-calendar-event-hover`. See [installation and ownership](theme-components.md)
for the transition from Wiblio's inline implementation.

- Draft confirmation should own its composer extension, modal, translations,
  and acceptance tests. It should work with Foundation independently of Wiblio,
  retaining the current new-topic-only scope. The component still depends on
  composer internals and requires compatibility checks after core updates.
- Calendar event hover should own opening the existing event popover on mouse
  entry and closing it after the pointer leaves both the event and popover.
  The current implementation extends the `full-calendar` component supplied by
  `discourse-calendar`; it does not depend directly on zlb-community or Wiblio
  design tokens. Preserve click, touch, and keyboard behavior, handle the absence
  of the calendar plugin, and verify cleanup and rapid movement between events.
- Calendar colors, event badge styling, toolbar layout, and
  `calendar-event-colors.js` belong to Wiblio's visual integration and should
  remain outside the hover component.

Independent components allow each feature to be tested, disabled, and reused
separately. They add packaging and release overhead without reducing the
underlying private-API coupling or creating a security boundary.
