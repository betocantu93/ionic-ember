/**
 * The `@ionic/react-router` test app (`react-router/test/base/src/App.tsx`) as route templates. Each page group is
 * a `Feature`: its part of `Router.map` and its registrations. A test module composes the features it needs.
 */
import type { TestContext } from '@ember/test-helpers';
import EmberRouter from '@ember/routing/router';
import {
  IonApp,
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { setupRoutes } from '../app.ts';

export type DSL = ThisParameterType<Parameters<typeof EmberRouter.map>[0]>;

export interface Feature {
  map(this: DSL): void;
  registrations: Record<string, unknown>;
}

const Application = <template>
  <IonApp><IonRouterOutlet /></IonApp>
</template>;

const links: [string, string][] = [
  ['Routing', '/routing'],
  ['Nested Outlet', '/nested-outlet'],
  ['Nested Outlet 2', '/nested-outlet2'],
  ['Replace Action', '/replace-action'],
  ['Content Change Navigation', '/content-change-navigation'],
  ['Tabs', '/tabs'],
  ['Multiple Tabs', '/multiple-tabs'],
  ['Tab History Isolation', '/tab-history-isolation'],
  ['Nested Tabs Relative Links', '/nested-tabs-relative-links'],
  ['Root Splat Tabs', '/root-splat-tabs'],
  ['Tab Search Params', '/tab-search-params'],
  ['Multi-Step Back', '/multi-step-back/a'],
  ['Direction None Back', '/direction-none-back/a'],
  ['Nested Params', '/nested-params'],
  ['Search Params', '/search-params'],
  ['Redirect Params', '/redirect-params'],
  ['Index Route Reuse', '/index-route-reuse'],
  ['Dynamic IonPage Classnames', '/dynamic-ionpage-classnames'],
  ['Stale View Cleanup', '/stale-view-cleanup/non-ionpage'],
  ['Overlays', '/overlays'],
];

const title = (link: [string, string]) => link[0];
const url = (link: [string, string]) => link[1];
/** Ids `Main.tsx` gives its items. */
const ITEM_IDS: Record<string, string> = { '/tabs': 'go-to-tabs' };
const itemId = (link: [string, string]) => ITEM_IDS[link[1]];

/** `pages/Main.tsx`, at `/`. */
const Main = <template>
  <IonPage data-pageid="home">
    <IonHeader><IonToolbar><IonTitle>React Router Test App</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonList>
        <IonListHeader><IonLabel>Navigation</IonLabel></IonListHeader>
        {{#each links as |link|}}
          <IonItem @routerLink={{url link}} id={{itemId link}}><IonLabel>{{title
                link
              }}</IonLabel></IonItem>
        {{/each}}
      </IonList>
    </IonContent>
  </IonPage>
</template>;

/** Registers the app: `IonApp` + root `IonRouterOutlet`, `Main` at `/`, and the given features. */
export function setupApp(context: TestContext, ...features: Feature[]): void {
  const registrations: Record<string, unknown> = {
    'template:application': Application,
    'template:index': Main,
  };
  for (const f of features) Object.assign(registrations, f.registrations);
  setupRoutes(
    context,
    function () {
      for (const f of features) f.map.call(this);
    },
    registrations,
  );
}
