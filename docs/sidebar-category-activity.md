# Sidebar category activity

The category tooltip initializer adds `SidebarCategoryActivity` through the sidebar
link's suffix component API, only for subcategory links in `forum` and `general-nav`.
Headers and the topic creation buttons do not receive an indicator.

The green dot uses `topicTrackingState.countNewAndUnread({ categoryId })`, including
descendant categories, following Discourse's personal new/unread state. The
component subscribes to state changes and removes its subscription on destruction.
Anonymous users have no indicator. The dot has a translated accessible label and
tooltip; navigation and the category name tooltip remain unchanged.
