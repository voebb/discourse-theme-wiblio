# Wiblio

## Color palettes

Wiblio includes Wiblio Default, Wiblio Dark, and the light **Wiblio Neutral** palette.
Neutral uses white surfaces and gray accents, retaining Wiblio's status colors.
The page background image is disabled for Neutral in `stylesheets/_base/html.scss`.
The header color menu offers Light, Neutral, Dark, and Auto. Selecting Neutral
forces light mode; the other options restore Wiblio Default as the light palette.
Palette changes reload the page and are remembered in this browser for both
anonymous and signed-in visitors, using Discourse's color-scheme cookie.

After installing or updating the theme, enable **Can be selected by users** for
**Wiblio Neutral** in the admin color palettes. Discourse imports theme palettes without
that flag, and only accepts a nondefault palette's cookie when it is selectable.
Keep Wiblio Default and Wiblio Dark as the theme's default light and dark palettes.
Renaming a palette in `about.json` creates a new palette in Discourse and removes
the old one. After a rename, reassign the theme's default palettes and enable user
selection for the new neutral palette. Browser selections pointing to removed
palette IDs need to be selected again in the header menu. The role-to-name mapping
in `wiblio-color-palettes.js` accepts the current names and the former Wiblio Light
and Neutral names; update that mapping for any further renames.
The theme's `only_theme_color_schemes` modifier includes Neutral in the available
palettes. `color-palette-selector.gjs` registers the header menu;
`wiblio-color-palettes.js` identifies the active theme's palettes and marks Neutral
for its light gray page background in `color-mappings.scss`.

The save/discard/continue dialog for unfinished new topics lives in
`wiblio-topic-draft-confirmation`. See the
[component installation guide](docs/theme-components.md) for setup.
Theme tests require Chat. For integration tests, also load Wiblio and
`wiblio-topic-type-selection`. The sidebar sends the section's main category
to the same topic creation hook as the forum and the community dashboard.

Discourse installs and attaches the components listed in `about.json` when
installing Wiblio. The bundle includes calendar hover previews, chat styling,
composer shortcuts, status shortcuts and history, and the draft confirmation
dialog. The Discourse server must be able to clone each listed repository.

When upgrading an existing Wiblio installation or syncing with
`discourse_theme watch`, check Wiblio's included components in the admin interface.
Install and attach any missing components. A normal theme update does not fetch
new component dependencies. See the [component installation guide](docs/theme-components.md)
for the full list and site prerequisites.

The component also supports Foundation independently; see its
[README](https://github.com/voebb/wiblio-chat-bubbles#readme) for setup and styling
variables. Full-page chat layout, shadows, transparent sidebar and footer, panel
border overrides, and community lobby layout remain in this theme. Full-page
chat styling lives in `stylesheets/templates/chat.scss`, so Foundation retains
its standard sidebar and panel borders when using only the bubble component.

`general-nav-header.js` extends the registered `forum` and `general-nav` sections
after Discourse initializes the community plugin. Their link tooltips show the full link
text. Category activity dots use a shared tracking subscription and leave existing
suffix components in place. The `general-nav` header action opens the configured
navigation category, using the same wide click area as the forum header in
`sidebar.scss`.

The sidebar footer shows legal links in community contexts and full-page chat.
`sidebar.scss` uses the `has-full-page-chat` body class to keep them visible when
chat is opened outside a community context.

The Wiblio community plugin renders the dashboard events and forum card links
and the topic-list heading. One dashboard observer keeps these elements up to
date on older community plugin versions. Individual event and subcategory
links remain independently clickable above the card link.
The top-corner arrow slides in on hover or keyboard focus, stays visible on touch
devices, and respects reduced motion.

The event popover's hover behavior lives in `wiblio-calendar-event-hover`.
Wiblio owns calendar colors, event badges, and toolbar layout.
Each mounted FullCalendar instance keeps its badges in sync with the event
colors, including the dot color used for timed events in the month view.

Dashboard topic cards use the same full-card click behavior as forum topic lists.
Links and controls within each card keep their individual actions. Pinned topics
use `dashboard-pinned-topic-card.gjs` with the shared community card styling, a
waving-hand emoji and small translated welcome label above the topic title.
The title link covers the whole card and has a visible
keyboard focus outline. It shows the same navigation arrow on hover, keyboard
focus, and touch devices as the events and forum cards. No other icons, excerpts,
or metadata are rendered.

The forum expander marks the current subcategory button with
`.w-community-category-button.is-active`. The theme updates this class on navigation.
The selected tile links back to all community categories and displays a noninteractive
clear-selection chip in its top corner. Wiblio restores the category URL when
the selection changes and keeps descriptions supplied by other components.

`ForumCategoryBreadcrumbs` renders the community category and selected subcategory
in the `discovery-above` outlet above the topic list at all viewport widths.
On the main category, a button switches between all topics (`/all`) and topics
directly in that category (`/none`). The community header and its title remain unchanged.
The clear-selection action also appears after the last category badge in the
breadcrumbs. Both clear-selection chips use the inactive filter style and appear
only when a subcategory is selected.

Community topic pages show the community main category and, when applicable, the
topic's subcategory in `.topic-category` and below the title in the header.
`community-category-context.js` resolves the community category for the topic
header, breadcrumbs, and forum filter. `community-topic-category.gjs` renders
community badges in `topic-category-link-wrapper` and `header-categories-wrapper`.
Discourse renders the default category links when the community category is
unavailable and retains ownership of private-message groups, tags, and featured links.

The "New" navigation tab is hidden on community forum category pages via
`list-controls.scss`; direct URLs remain accessible.

On group pages, `group-owner-navigation.js` and `templates/user.scss` show
`.user-primary-navigation` to owners of the displayed group, admins, and global
moderators, including on group subpages. Category moderators without group
ownership, other members, and anonymous visitors do not see it. This changes
navigation visibility only; server permissions still apply.

Community topic-list filters use segmented navigation styled in
`list-controls.scss`. `community-topic-navigation.js` keeps the links visible on
mobile as well, with horizontal scrolling when space is limited.

`topic-card-context.js` defines which lists use Wiblio topic cards. The topic-list
transformers and desktop bulk-selection placement share that check. Bulk
selection is moved into navigation controls on discovery topic lists, excluding
documentation categories; other routes retain the incoming transformer value.
Header and bulk-selection styles in `organisms/topic-list.scss` are scoped to
`.topic-list.--d-topic-cards`, leaving standard tables' headers and controls intact.

The `serialize_topic_excerpts` modifier in `about.json` includes excerpts in topic
list responses for both pinned and unpinned topics. High-context topic cards
display these excerpts using the core `TopicExcerpt` component, limited to two
lines by `stylesheets/molecules/topic-cards.scss`. The dashboard topic list passes
`hideExcerpt` to omit excerpts; title-only pinned dashboard cards also omit them.

`topic-card-avatar.gjs` renders the system user's small site logo with the core
`DLightDarkImg` component, respecting the active light, dark, or automatic mode.
This applies to both the topic creator and reply avatars. Without a dark logo,
the existing logo remains visible. Custom system avatars and other users retain
the standard avatar helper.
Logo detection resolves relative and absolute image URLs against the current
origin before comparing them: the system avatar can be relative while the site
logo setting is absolute.

The dashboard topic list fades at both vertical edges in `organisms/grid.scss`.
At the large breakpoint, the topic list scrolls independently inside the dashboard
column so the fades remain at the viewport edges and the create-topic action stays
outside the mask. Topic-body padding keeps the first and last cards fully readable
at the scroll boundaries.

When the community plugin is enabled, `back-to-community-button.gjs` replaces
the mobile chat header's forum label with the translated community label. It
preserves the link, icon, and rendering markers and leaves other links unchanged.

**Theme Summary**

For more information working with and installing Discourse, please see the [Discourse documentation](https://meta.discourse.org/t/introduction-to-discourse-development).

## Developing locally

The Wiblio topic selector requires Discourse 2026.11 or later.
Read `about.json` on your branch for the installed component list. At the
`2.0.0-rc.1` baseline, `d-compat/2026.7` lists all five components and
`main` lists only Chat Bubbles. Calendar hover uses the post-event calendar
UI in `discourse-events`, called `discourse-calendar` in older Discourse releases.

When Discourse runs in the local `discourse_dev` Docker container, run Rails
commands inside that container via `bin/docker/exec` from the Discourse root.
Booting Rails on the host rewrites the generated `public/fonts` and
`public/images/emoji` symlinks to host gem paths that the container cannot read.
If fonts or emojis return 404 afterward, restore those symlinks using the
container's Bundler-resolved gem paths, then verify an emoji URL and
`/fonts/InterVariable.woff2` return HTTP 200.

To develop the theme on a local instance of discourse, you need the `discourse_theme` gem. Run the following commands in the root folder of the theme:

```sh
gem install discourse_theme
```

Once it’s installed, run:

```sh
discourse_theme watch .
```

You‘ll be asked for:

- The default URL of your discourse instance. You should check this, but it’s probably `http://localhost:4200`
- An API key for your discourse instance. To get this, in your browser go to the admin section of your running discourse instance, and choose the `Advanced` section in the main navigation. In there, click the `API keys` link. Create a new API key, scoped to your user.

When asked which theme, if this is your first time developing the theme locally, choose `Create and sync with a new theme`. If you are continuing development of the theme, choose `Sync with existing theme: 'wiblio' (id:2)` (the `id` mentioned will vary, dependent on how many time you’ve chosen to `Create and sync with a new theme`).

When successful, you’ll see the messages below (your URL may differ). Visit the URL given to see your discourse instance rendered with the local Wiblio theme. Any changes you make will be visible in your browser.

```
✔ Theme uploaded (id:1)
i Preview: http://localhost:4200/?preview_theme_id=1
```

The theme’s `back-to-top.gjs` shows a floating scroll-to-top button after 300px
on community category topic lists and, below the `md` viewport breakpoint, on
the community dashboard. It respects reduced motion and uses translated labels.

The `message-bus-startup` pre-initializer prevents topic tracking from starting
MessageBus polling before the core instance initializer configures its AJAX
adapter. Core still controls when polling starts, including keeping it stopped
for anonymous visitors on login-required sites.

`forum-list-scroll.js` positions the topic list below the sticky header, list
controls, and breadcrumbs after same-tab link navigation from forum controls,
breadcrumbs, or the category expander. Direct visits and browser history navigation
retain the normal scroll behavior.

Button appearance belongs in `stylesheets/atoms/button.scss`; positioning, width,
and surrounding layout stay in their component stylesheets. The shared
`button-special($margin-bottom: 0px, $size: md)` mixin sets only height for its
size variants: `sm` uses `--space-8`, `md` uses `--space-10`, and `lg` uses
`--space-12` (2rem, 2.5rem, and 3rem with the default spacing scale). It leaves
font size and padding unchanged. Use `@include mixins.button-special($size: sm)`
or combine it with the existing margin argument, for example
`@include mixins.button-special($margin-bottom: 1rem, $size: lg)`.

`button-shadow($offset-y: 3px, $hover-background: var(--d-hover))` shares the
raised shadow and hover/active colors between special buttons and navbar controls.
It leaves sizing, borders, rounding, and positioning to the caller; navbar margin
animation remains in `stylesheets/organisms/navbar.scss`.
