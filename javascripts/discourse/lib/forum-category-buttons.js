const BUTTON_SELECTOR =
  ".w-community-category-header .w-community-grid--category-expander a.w-community-category-button";
const CHIP_CLASS = "w-forum-category-reset";
const overrides = new WeakMap();
let nextChipId = 0;

function syncResetChip(button, label) {
  let chip = button.querySelector(`:scope > .${CHIP_CLASS}`);
  if (!chip && label) {
    chip = button.ownerDocument.createElement("span");
    chip.className = `discourse-tag ${CHIP_CLASS}`;
    chip.id = `w-category-reset-chip-${++nextChipId}`;
    button.append(chip);
  }

  if (!chip) {
    return;
  }

  const previous = button.getAttribute("aria-describedby");
  const descriptions = new Set(previous?.split(/\s+/).filter(Boolean));
  if (label) {
    if (chip.textContent !== label) {
      chip.textContent = label;
    }
    descriptions.add(chip.id);
  } else {
    descriptions.delete(chip.id);
    chip.remove();
  }

  const description = [...descriptions].join(" ");
  if (!description) {
    button.removeAttribute("aria-describedby");
  } else if (description !== previous) {
    button.setAttribute("aria-describedby", description);
  }
}

export default function updateForumCategoryButtons(
  root,
  { categoryUrl, resetUrl, resetLabel }
) {
  const base = (root.ownerDocument ?? root).baseURI;
  const categoryPath = categoryUrl && new URL(categoryUrl, base).pathname;

  for (const button of root.querySelectorAll(BUTTON_SELECTOR)) {
    const renderedHref = button.getAttribute("href");
    const previous = overrides.get(button);
    // Glimmer can update the link while the same tile is still mounted.
    const originalHref =
      renderedHref === previous?.href ? previous.originalHref : renderedHref;
    const active = Boolean(
      originalHref &&
      categoryPath &&
      new URL(originalHref, base).pathname === categoryPath
    );
    const href = active && resetUrl ? resetUrl : originalHref;

    button.classList.toggle("is-active", active);
    if (active && resetUrl) {
      overrides.set(button, { originalHref, href });
    } else {
      overrides.delete(button);
    }
    if (href !== renderedHref) {
      button.setAttribute("href", href);
    }

    syncResetChip(button, active && resetUrl ? resetLabel : null);
  }
}
