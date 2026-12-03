/** Pages of `@ionic/react`'s test app (`react/test/base/src/pages`): `Tabs.tsx`, `TabsSimilarPrefixes.tsx`. */
import type { TOC } from '@ember/component/template-only';
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonLabel,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

const HomePage: TOC<{ Args: { n: string; title: string } }> = <template>
  <IonPage data-testid="home{{@n}}-page">
    <IonHeader><IonToolbar><IonTitle
        >{{@title}}</IonTitle></IonToolbar></IonHeader>
    <IonContent><div data-testid="home{{@n}}-content">{{@title}}
        Content</div></IonContent>
  </IonPage>
</template>;

export const tabsSimilarPrefixes: Feature = {
  map() {
    this.route('tabs-similar-prefixes', function () {
      this.route('home');
      this.route('home2');
      this.route('home3');
    });
  },
  registrations: {
    'template:tabs-similar-prefixes': <template>
      <IonTabs data-testid="tabs-similar-prefixes">
        <IonRouterOutlet />
        <IonTabBar slot="bottom" data-testid="tab-bar">
          <IonTabButton
            @tab="home"
            @href="/tabs-similar-prefixes/home"
            data-testid="home-tab"
          ><IonLabel>Home</IonLabel></IonTabButton>
          <IonTabButton
            @tab="home2"
            @href="/tabs-similar-prefixes/home2"
            data-testid="home2-tab"
          ><IonLabel>Home 2</IonLabel></IonTabButton>
          <IonTabButton
            @tab="home3"
            @href="/tabs-similar-prefixes/home3"
            data-testid="home3-tab"
          ><IonLabel>Home 3</IonLabel></IonTabButton>
        </IonTabBar>
      </IonTabs>
    </template>,
    'route:tabs-similar-prefixes.index': redirectTo(
      '/tabs-similar-prefixes/home',
    ),
    'template:tabs-similar-prefixes.home': <template>
      <HomePage @n="" @title="Home" />
    </template>,
    'template:tabs-similar-prefixes.home2': <template>
      <HomePage @n="2" @title="Home 2" />
    </template>,
    'template:tabs-similar-prefixes.home3': <template>
      <HomePage @n="3" @title="Home 3" />
    </template>,
  },
};

/** `Tabs.tsx`: a tab button with an `onClick` and no `href`; the tab route renders a bare `IonLabel`. */
export function reactTabs(onClick: () => void): Feature {
  return {
    map() {
      this.route('tabs', function () {
        this.route('tab1');
      });
    },
    registrations: {
      'template:tabs': <template>
        <IonPage>
          <IonTabs>
            <IonRouterOutlet />
            <IonTabBar slot="bottom">
              <IonTabButton @tab="tab1" @onClick={{onClick}}><IonLabel>Click
                  Handler</IonLabel></IonTabButton>
            </IonTabBar>
          </IonTabs>
        </IonPage>
      </template>,
      'route:tabs.index': redirectTo('/tabs/tab1'),
      'template:tabs.tab1': <template>
        <IonLabel>Tab 1</IonLabel>
      </template>,
    },
  };
}
