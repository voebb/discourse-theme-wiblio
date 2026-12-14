import Category from "discourse/models/category";

export default function resolveCommunityCategory({
  category,
  enabled,
  communityCategoryService,
}) {
  if (!enabled || !category) {
    return null;
  }

  const id =
    communityCategoryService?.communityCategoryIdForCategory?.(category);
  return id ? (Category.findById(id) ?? null) : null;
}
