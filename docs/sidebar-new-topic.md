# Sidebar topic creation

`sidebar-new-topic.gjs` adds the topic creation footer to the community sidebar's
`forum` and `general-nav` sections. The forum uses the current community category;
general navigation uses `zlb_community_nav_category`. Only signed-in users with
topic creation permission in the target category see the button.

The sidebar uses Discourse's `create-topic-button-click` hook with the section's
main category. When enabled, `wiblio-topic-type-selection` opens the same
selection as the forum and the dashboard. Without a handler, the button calls
`openNewTopic({ category })`, preserving standard draft handling.

The `after-sidebar-sections` outlet mounts the component inside each desktop or
mobile sidebar. Ember portals append the footer to the matching sections.
A mutation observer watches that sidebar for replaced sections and disconnects
when the outlet is removed. The theme stylesheet hides the footer when its
section is collapsed.

Keep the header button width, collapse button offset, and header separator scoped
to the `forum` and `general-nav` sections. These rules implement their category
header layout and must not apply to the standard sidebar sections.

For manual verification, check both buttons after switching communities, confirm
the selected main category in the composer, and check collapsed sections and the
mobile menu. Also check an anonymous user and a category without create permission.
With topic type selection enabled, verify the popup and the category after
selecting each available type; with it disabled, verify direct composer opening.
