import { apiInitializer } from "discourse/lib/api";
import WiblioColorSelector from "../components/wiblio-color-selector";
import { applyNeutralPaletteClass } from "../lib/wiblio-color-palettes";

export default apiInitializer((api) => {
  applyNeutralPaletteClass(api.container.lookup("service:site"));

  api.headerIcons.delete("interface-color-selector");
  api.headerIcons.add("wiblio-color-selector", WiblioColorSelector, {
    after: "language-switcher",
    before: "search",
  });
});
