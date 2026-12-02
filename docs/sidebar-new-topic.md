# Sidebar topic creation

`sidebar-new-topic.gjs` adds the topic creation footer to the community sidebar's
`forum` and `general-nav` sections. The forum uses the current community category;
general navigation uses `zlb_community_nav_category`. Only signed-in users with
topic creation permission in the target category see the button.

When `zlb-topic-type-selection` is available and enabled, the button opens its
`SelectTopicTypeModal` with the section's main category. The plugin handles the
selected topic type and passes that category to the composer. The modal import is
optional; without the plugin or when disabled, the button calls the composer
service's `openNewTopic({ category })`, preserving standard draft handling.

Section has no footer outlet, so Ember
portals append the footer to each section. A mutation observer tracks replaced
sidebar elements, including the mobile menu, and disconnects on destruction.
The theme stylesheet hides the footer when its section is collapsed.

Keep the header button width, collapse button offset, and header separator scoped
to the `forum` and `general-nav` sections. These rules implement their category
header layout and must not apply to the standard sidebar sections.

For manual verification, check both buttons after switching communities, confirm
the selected main category in the composer, and check collapsed sections and the
mobile menu. Also check an anonymous user and a category without create permission.
With topic type selection enabled, verify the popup and the category after
selecting each available type; with it disabled, verify direct composer opening.
