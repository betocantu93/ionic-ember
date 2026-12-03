/**
 * Page groups of `react-router/test/base/src/pages` that use relative links: nested-tabs-relative-links,
 * root-splat-tabs. React Router's `<Link to>` is `<IonRouterLink @routerLink>`, which resolves a relative link the
 * same way: against the route it is rendered in.
 */
import type { TOC } from '@ember/component/template-only';
import {
  IonPage,
  IonContent,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonLabel,
  IonRouterLink,
  IonTabs,
  IonTabBar,
  IonTabButton,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { redirectTo } from '../routes.ts';
import type { Feature } from './index.gts';

const Header: TOC<{
  Args: { title: string; back?: boolean; defaultHref?: string };
}> = <template>
  <IonHeader>
    <IonToolbar>
      {{#if @back}}
        <IonButtons slot="start"><IonBackButton
            @defaultHref={{@defaultHref}}
          /></IonButtons>
      {{/if}}
      <IonTitle>{{@title}}</IonTitle>
    </IonToolbar>
  </IonHeader>
</template>;

const TabContent: TOC<{
  Args: { pageId: string; title: string; testid: string; text: string };
}> = <template>
  <IonPage data-pageid={{@pageId}}>
    <Header @title={{@title}} />
    <IonContent>
      <div data-testid={{@testid}}>{{@text}}</div>
    </IonContent>
  </IonPage>
</template>;

const TabBar: TOC<{ Args: { base: string } }> = <template>
  <IonTabBar slot="bottom">
    <IonTabButton @tab="tab1" @href="{{@base}}/tab1"><IonLabel>Tab 1</IonLabel></IonTabButton>
    <IonTabButton @tab="tab2" @href="{{@base}}/tab2"><IonLabel>Tab 2</IonLabel></IonTabButton>
    <IonTabButton @tab="tab3" @href="{{@base}}/tab3"><IonLabel>Tab 3</IonLabel></IonTabButton>
  </IonTabBar>
</template>;

// ---------------------------------------------------------------------------------------------------------------
// nested-tabs-relative-links
// ---------------------------------------------------------------------------------------------------------------

const NTRL = '/nested-tabs-relative-links';

/**
 * React: a bare outlet whose `*` route renders the tabs, without an IonPage. Here the outlet's only child is the
 * pathless `tabs` route.
 */
export const nestedTabsRelativeLinks: Feature = {
  map() {
    this.route('nested-tabs-relative-links', function () {
      this.route('tabs', { path: '' }, function () {
        this.route('tab1', function () {
          this.route('page-a');
          this.route('page-b');
        });
        this.route('tab2');
        this.route('tab3');
        this.route('not-found', { path: '*path' });
      });
    });
  },
  registrations: {
    'template:nested-tabs-relative-links': <template>
      <IonRouterOutlet />
    </template>,
    'route:nested-tabs-relative-links.index': redirectTo(
      'nested-tabs-relative-links.tabs.tab1',
    ),
    'template:nested-tabs-relative-links/tabs': <template>
      <IonTabs>
        <IonRouterOutlet />
        <TabBar @base={{NTRL}} />
      </IonTabs>
    </template>,
    'route:nested-tabs-relative-links.tabs.index': redirectTo(
      'nested-tabs-relative-links.tabs.tab1',
    ),
    // Tab1RouterOutlet
    'template:nested-tabs-relative-links/tabs/tab1': <template>
      <IonRouterOutlet />
    </template>,
    'template:nested-tabs-relative-links/tabs/tab1/index': <template>
      <IonPage data-pageid="nested-tabs-relative-tab1">
        <Header @title="Tab 1" />
        <IonContent>
          <div data-testid="tab1-content">
            <p>Tab 1 - Home Page</p>
            {{! Relative link - should navigate to /nested-tabs-relative-links/tab1/page-a }}
            <IonRouterLink
              @routerLink="page-a"
              data-testid="link-relative-page-a"
            >Go to Page A (relative)</IonRouterLink>
            <br />
            {{! Absolute link - should also work }}
            <IonRouterLink
              @routerLink="/nested-tabs-relative-links/tab1/page-a"
              data-testid="link-absolute-page-a"
            >Go to Page A (absolute)</IonRouterLink>
            <br />
            {{! Another relative link }}
            <IonRouterLink
              @routerLink="page-b"
              data-testid="link-relative-page-b"
            >Go to Page B (relative)</IonRouterLink>
          </div>
        </IonContent>
      </IonPage>
    </template>,
    'template:nested-tabs-relative-links/tabs/tab1/page-a': <template>
      <IonPage data-pageid="nested-tabs-relative-page-a">
        <Header
          @title="Page A"
          @back={{true}}
          @defaultHref="/nested-tabs-relative-links/tab1"
        />
        <IonContent>
          <div data-testid="page-a-content">This is Page A within Tab 1</div>
        </IonContent>
      </IonPage>
    </template>,
    'template:nested-tabs-relative-links/tabs/tab1/page-b': <template>
      <IonPage data-pageid="nested-tabs-relative-page-b">
        <Header
          @title="Page B"
          @back={{true}}
          @defaultHref="/nested-tabs-relative-links/tab1"
        />
        <IonContent>
          <div data-testid="page-b-content">This is Page B within Tab 1</div>
        </IonContent>
      </IonPage>
    </template>,
    'template:nested-tabs-relative-links/tabs/tab2': <template>
      <TabContent
        @pageId="nested-tabs-relative-tab2"
        @title="Tab 2"
        @testid="tab2-content"
        @text="Tab 2 Content"
      />
    </template>,
    'template:nested-tabs-relative-links/tabs/tab3': <template>
      <TabContent
        @pageId="nested-tabs-relative-tab3"
        @title="Tab 3"
        @testid="tab3-content"
        @text="Tab 3 Content"
      />
    </template>,
    'template:nested-tabs-relative-links/tabs/not-found': <template>
      <IonPage data-pageid="nested-tabs-relative-404">
        <IonContent>
          <p data-testid="not-found">404 - Not Found</p>
        </IonContent>
      </IonPage>
    </template>,
  },
};

// ---------------------------------------------------------------------------------------------------------------
// root-splat-tabs
// ---------------------------------------------------------------------------------------------------------------

const RST = '/root-splat-tabs';

/** React: the `/root-splat-tabs/*` route renders the tabs straight in the root outlet. */
export const rootSplatTabs: Feature = {
  map() {
    this.route('root-splat-tabs', function () {
      this.route('tab1', function () {
        this.route('page-a');
      });
      this.route('tab2');
      this.route('tab3');
      this.route('not-found', { path: '*path' });
    });
  },
  registrations: {
    'template:root-splat-tabs': <template>
      <IonTabs>
        <IonRouterOutlet />
        <TabBar @base={{RST}} />
      </IonTabs>
    </template>,
    'route:root-splat-tabs.index': redirectTo('root-splat-tabs.tab1'),
    // Tab1RouterOutlet
    'template:root-splat-tabs/tab1': <template>
      <IonPage><IonRouterOutlet /></IonPage>
    </template>,
    'template:root-splat-tabs/tab1/index': <template>
      <IonPage data-pageid="root-splat-tab1">
        <Header @title="Tab 1" />
        <IonContent>
          <div data-testid="root-splat-tab1-content">
            <p>Tab 1 - Home Page (Root Splat Test)</p>
            <IonRouterLink
              @routerLink="page-a"
              data-testid="link-relative-page-a"
            >Go to Page A (relative)</IonRouterLink>
            <br />
            <IonRouterLink
              @routerLink="/root-splat-tabs/tab1/page-a"
              data-testid="link-absolute-page-a"
            >Go to Page A (absolute)</IonRouterLink>
          </div>
        </IonContent>
      </IonPage>
    </template>,
    'template:root-splat-tabs/tab1/page-a': <template>
      <IonPage data-pageid="root-splat-page-a">
        <Header
          @title="Page A"
          @back={{true}}
          @defaultHref="/root-splat-tabs/tab1"
        />
        <IonContent>
          <div data-testid="root-splat-page-a-content">This is Page A within Tab
            1 (Root Splat Test)</div>
        </IonContent>
      </IonPage>
    </template>,
    'template:root-splat-tabs/tab2': <template>
      <TabContent
        @pageId="root-splat-tab2"
        @title="Tab 2"
        @testid="root-splat-tab2-content"
        @text="Tab 2 Content (Root Splat Test)"
      />
    </template>,
    'template:root-splat-tabs/tab3': <template>
      <TabContent
        @pageId="root-splat-tab3"
        @title="Tab 3"
        @testid="root-splat-tab3-content"
        @text="Tab 3 Content (Root Splat Test)"
      />
    </template>,
    'template:root-splat-tabs/not-found': <template>
      <IonPage data-pageid="root-splat-404">
        <IonContent>
          <p data-testid="root-splat-not-found">404 - Not Found (Root Splat
            Test)</p>
        </IonContent>
      </IonPage>
    </template>,
  },
};
