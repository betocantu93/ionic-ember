import { setupIonicEmber } from "ionic-ember";
import "@ionic/core/css/ionic.bundle.css";
import "@ionic/core/css/palettes/dark.class.css";
import "./styles.css";

/**
 * Mode and palette: the URL wins (`?ionic:mode=md`, `?dark=1`; the docs site passes its own theme), then what the
 * Settings tab saved, then iOS mode and the system palette.
 */
const params = new URLSearchParams(window.location.search);

function choice(key: string): string | null {
  return params.get(key) ?? localStorage.getItem(`demo:${key}`);
}

const mode = choice("ionic:mode");
setupIonicEmber({ mode: mode === "md" ? "md" : "ios" });

const dark = choice("dark");
const prefersDark = window.matchMedia("(prefers-color-scheme: dark)").matches;
document.documentElement.classList.toggle(
  "ion-palette-dark",
  dark === null ? prefersDark : dark === "1",
);
