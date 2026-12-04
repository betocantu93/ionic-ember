# Without an Ember app

`ionic-ember/standalone` renders Glimmer components with Ionic into any page, with Ember's `renderComponent`: a plain
Vite page, an island in another framework's page, a micro-frontend. There is no resolver and no router. A minimal
owner holds the services that mounts share.

```ts
import "@ionic/core/css/ionic.bundle.css";
import { setupIonicEmber } from "ionic-ember";
import { mountIonic, createIonicOwner } from "ionic-ember/standalone";
import App from "./app.gts";
import Session from "./session.ts";

setupIonicEmber({ mode: "ios" });

const owner = createIonicOwner({ services: { session: Session } });

const app = mountIonic(App, {
  into: document.querySelector("#app")!,
  owner,
  args: { title: "Hello" },
});

// later
app.destroy();
```

- `createIonicOwner({ services })` takes instances or classes; classes are created on first lookup, with the owner
  set, so `@service session` works inside the mounted components, their modals and their nav pages.
- Several mounts can share one owner, and so share services.
- `args` can be a plain object with getters, to pass values that change.
- `mountIonic` calls `setupIonicEmber` itself if nothing did; `destroy()` tears down the render and the owner it
  created.

## What works, what doesn't

| Works                                                 | Not available                                                                |
| ----------------------------------------------------- | ---------------------------------------------------------------------------- |
| Every component, `@onUpdate`, icons                   | `IonRouterOutlet` stacks, routed tabs, `service:ion-router` / `useIonRouter` |
| Inline overlays, `use*` functions, controllers        | `@route` on links (no route names); `@routerLink` reloads the page           |
| `IonNav` with Glimmer pages, lifecycle events in them | Loose-mode templates, resolver lookups                                       |
| `IonTabs` with `IonTab`                               |                                                                              |
| `useBackButton`, `useKeyboard`, `ionAnimation`        |                                                                              |

For stack navigation without the router, use [`IonNav`](../components/nav): it pushes and pops Glimmer components
with the same transitions and swipe back, without URLs.
