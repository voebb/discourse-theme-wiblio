import { listColorSchemes } from "discourse/lib/color-scheme-picker";
import { currentThemeId } from "discourse/lib/theme-selector";

const PALETTE_NAMES = {
  light: ["Wiblio Default", "Wiblio Light"],
  neutral: ["Wiblio Neutral", "Neutral"],
};

export function wiblioColorPalette(site, mode) {
  const palettes = listColorSchemes(site)?.filter(
    (palette) => palette.theme_id === currentThemeId()
  );

  for (const name of PALETTE_NAMES[mode] || []) {
    const palette = palettes?.find((candidate) => candidate.name === name);
    if (palette) {
      return palette;
    }
  }
}

export function applyNeutralPaletteClass(site) {
  const neutral = wiblioColorPalette(site, "neutral");
  const lightSchemeId =
    document.querySelector("link.light-scheme")?.dataset.schemeId;

  document.documentElement.classList.toggle(
    "wiblio-neutral-palette",
    !!neutral && Number(lightSchemeId) === neutral.id
  );
}
