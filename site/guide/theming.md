# Theming and platform

Everything here is Ionic's own: ionic-ember adds nothing on top, so [Ionic's theming
docs](https://ionicframework.com/docs/theming/basics) apply as they are.

## Mode

`setupIonicEmber(config)` takes Ionic's config. Without `mode`, Ionic picks `ios` on iOS and `md` elsewhere.

```ts
setupIonicEmber({
  mode: "ios",
  backButtonText: "Back",
  swipeBackEnabled: true,
});
```

The mode is read once, at startup. A component can override it with `mode="md"`. The demo's Settings tab switches
modes by saving the choice and reloading; the docs pass `?ionic:mode=md` in the URL, which Ionic reads when the
config does not set a mode.

## Palettes and colors

Ionic's CSS variables do the work. For a dark palette, import one of core's palettes:

```ts
import "@ionic/core/css/palettes/dark.system.css"; // follows the OS
// or dark.class.css, then toggle the class yourself:
document.documentElement.classList.toggle("ion-palette-dark", dark);
```

`color="primary"` (or any color name) works on every component that has a color; define your own with
`--ion-color-*` variables.

## Platform

```ts
import { isPlatform, getPlatforms, getConfig } from "ionic-ember";

isPlatform("ios"); // true on iPhone and iPad
getPlatforms(); // ['iphone', 'ios', 'mobile', 'mobileweb']
getConfig()?.get("mode"); // 'ios' | 'md'
```
