/**
 * Strategy A (DESIGN 9.10, docs/ROUTE-MANAGER-SPIKE.md). Runs only where ember-source has the Route Manager API
 * (>= 7.5); on 7.4 every module below is skipped. Set `VITE_EXPECT_ROUTE_MANAGER=true` (the 7.5 CI job does) to
 * turn "skipped" into a failure.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import {
  visit,
  click,
  currentURL,
  settled,
  waitFor,
} from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import Controller from '@ember/controller';
import { service } from '@ember/service';
import type RouterService from '@ember/routing/router-service';
import Route from '@ember/routing/route';
import type Transition from '@ember/routing/transition';
import { precompileTemplate } from '@ember/template-compilation';
import { renderComponent, renderSettled } from '@ember/renderer';
import type { TOC } from '@ember/component/template-only';
import {
  IonApp,
  IonPage,
  IonContent,
  IonButton,
  IonBackButton,
  IonTabs,
  IonTabBar,
  IonTabButton,
  IonLabel,
} from 'ionic-ember';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { setupIonicRouter } from '#src/setup.ts';
import {
  IonRoute,
  installIonRouteManager,
  isRouteManagerSupported,
  ManagerRouteSource,
} from '#src/route-manager/index.ts';
import { reportsFor } from '#src/route-manager/manager.ts';
import { setupRoutes, ionRouter, pages, visiblePages } from '../helpers/app.ts';

const supported = installIonRouteManager();
const moduleA = supported ? module : module.skip;

module('Acceptance | route manager (strategy A) | availability', function () {
  test('the Route Manager API is found when the build expects it', function (assert) {
    const expected = import.meta.env['VITE_EXPECT_ROUTE_MANAGER'] === 'true';
    if (expected) {
      assert.true(
        isRouteManagerSupported(),
        'VITE_EXPECT_ROUTE_MANAGER is set: strategy A must run, not be skipped',
      );
    } else {
      assert.strictEqual(supported, isRouteManagerSupported());
    }
  });
});

// -----------------------------------------------------------------------------------------------------------------
// Classic behavior through the proxy: routes extend IonRoute, Ember renders them with {{outlet}} (no Ionic outlet).
// -----------------------------------------------------------------------------------------------------------------

const calls: string[] = [];
let releaseSlow: (() => void) | undefined;

class PostsController extends Controller {
  queryParams = ['sort'];
  sort = 'asc';
  greeting = 'from the controller';
}

/** The classic scenarios' route classes, built on `Base` (IonRoute, or Route as the control). */
function classicRoutes(Base: typeof Route) {
  class PostsRoute extends Base {
    queryParams = { sort: { refreshModel: true } };
    beforeModel() {
      calls.push('posts:beforeModel');
    }
    model(params: { sort: string }) {
      calls.push(`posts:model:${params.sort}`);
      return { sort: params.sort, posts: ['1', '2'] };
    }
    afterModel() {
      calls.push('posts:afterModel');
    }
    setupController(
      controller: Controller,
      model: unknown,
      transition: Transition,
    ) {
      super.setupController(controller, model, transition);
      calls.push('posts:setupController');
    }
    activate() {
      calls.push('posts:activate');
    }
    deactivate() {
      calls.push('posts:deactivate');
    }
  }

  class PostRoute extends Base {
    model(params: { post_id: string }) {
      return { id: params.post_id };
    }
  }

  class OldRoute extends Base {
    @service declare router: RouterService;
    redirect() {
      this.router.transitionTo('posts.post', '2');
    }
  }

  class SlowRoute extends Base {
    model() {
      return new Promise<{ ok: boolean }>((resolve) => {
        releaseSlow = () => resolve({ ok: true });
      });
    }
  }

  class BrokenRoute extends Base {
    model(): Promise<never> {
      return Promise.reject(new Error('broken model'));
    }
  }
  class LegacyRoute extends Base {
    model() {
      return { id: 'legacy-1' };
    }
  }
  return {
    PostsRoute,
    PostRoute,
    OldRoute,
    SlowRoute,
    BrokenRoute,
    LegacyRoute,
  };
}

class LegacyController extends Controller {
  greeting = 'hbs self is the controller';
}

class IonLegacyRoute extends IonRoute {
  model() {
    return { id: 'legacy-1' };
  }
}

const ClassicApplication = <template>
  <div id="app">{{outlet}}</div>
</template>;
const PostsTemplate: TOC<{
  Args: { model: { sort: string }; controller: PostsController };
}> = <template>
  <div id="posts" data-sort={{@model.sort}}>{{@controller.greeting}}</div>
  <div id="posts-child">{{outlet}}</div>
</template>;
const PostTemplate: TOC<{ Args: { model: { id: string } } }> = <template>
  <span id="post" data-id={{@model.id}}>Post {{@model.id}}</span>
</template>;
const SlowTemplate: TOC<{ Args: { model: { ok: boolean } } }> = <template>
  <span id="slow">loaded {{@model.ok}}</span>
</template>;
const SlowLoading = <template>
  <span id="slow-loading">loading</span>
</template>;
const BrokenError: TOC<{ Args: { model: Error } }> = <template>
  <span id="broken-error">{{@model.message}}</span>
</template>;
/* eslint-disable ember/template-no-capital-arguments -- Ember's route wrapper takes `@Component` */
// eslint-disable-next-line @typescript-eslint/no-explicit-any
const WrapperHost: TOC<{ Args: Record<string, any> }> = <template>
  <@wrapper
    @Component={{@component}}
    @bucket={{@bucket}}
    @context={{@context}}
  />
</template>;
/* eslint-enable ember/template-no-capital-arguments */
const LegacyHbs = precompileTemplate(
  '<p id="legacy">{{this.greeting}} / {{@model.id}}</p>',
  { strictMode: false },
);

const classicVariants = [
  { label: 'IonRoute (proxy manager)', Base: IonRoute, proxied: true },
  { label: 'Route (control, classic manager)', Base: Route, proxied: false },
] as const;

for (const { label, Base, proxied } of classicVariants) {
  const {
    PostsRoute,
    PostRoute,
    OldRoute,
    SlowRoute,
    BrokenRoute,
    LegacyRoute,
  } = classicRoutes(Base);
  (proxied ? moduleA : module)(
    `Acceptance | route manager (strategy A) | classic routes, {{outlet}}: ${label}`,
    function (hooks) {
      setupApplicationTest(hooks);
      hooks.beforeEach(function (this: TestContext) {
        calls.length = 0;
        releaseSlow = undefined;
        setupRoutes(
          this,
          function () {
            this.route('posts', function () {
              this.route('post', { path: '/:post_id' });
            });
            this.route('old');
            this.route('slow');
            this.route('broken');
            // The strict resolver is not "module based": the DSL does not add `*_loading`/`*_error` by itself.
            this.route('slow_loading');
            this.route('broken_error', {
              path: '/_unused_dummy_error_path_route_broken/:error',
            });
            this.route('legacy');
          },
          {
            'template:application': ClassicApplication,
            'template:posts': PostsTemplate,
            'template:posts/post': PostTemplate,
            'template:slow': SlowTemplate,
            'template:slow_loading': SlowLoading,
            'template:broken_error': BrokenError,
            'template:legacy': LegacyHbs,
            'controller:posts': PostsController,
            'controller:legacy': LegacyController,
            'route:posts': PostsRoute,
            'route:posts/post': PostRoute,
            'route:old': OldRoute,
            'route:slow': SlowRoute,
            'route:broken': BrokenRoute,
            'route:legacy': LegacyRoute,
          },
        );
      });

      test('model hooks, controller and nested {{outlet}} run as classic', async function (assert) {
        await visit('/posts/1');
        assert.deepEqual(calls, [
          'posts:beforeModel',
          'posts:model:asc',
          'posts:afterModel',
          'posts:activate',
          'posts:setupController',
        ]);
        assert.dom('#posts').hasAttribute('data-sort', 'asc');
        assert.dom('#posts').hasText('from the controller');
        assert.dom('#posts-child #post').hasAttribute('data-id', '1');
      });

      test('the manager reports invokable, context, controller and owner per level', async function (assert) {
        await visit('/posts/1');
        const reports = reportsFor(this.owner);
        if (!proxied) {
          assert.strictEqual(
            reports.size,
            0,
            'plain Route levels are not reported',
          );
          return;
        }
        const posts = reports.get('posts');
        const post = reports.get('posts.post');
        const route = this.owner.lookup('route:posts') as InstanceType<
          typeof PostsRoute
        > & {
          currentModel: unknown;
          controller: unknown;
        };
        assert.strictEqual(
          posts?.component,
          PostsTemplate,
          'a .gts route template is its own invokable',
        );
        assert.strictEqual(posts?.context, route.currentModel);
        assert.strictEqual(posts?.controller, route.controller);
        assert.strictEqual(posts?.owner, this.owner);
        assert.deepEqual(post?.context, { id: '1' });
        await visit('/posts/2');
        assert.deepEqual(
          reports.get('posts.post')?.context,
          { id: '2' },
          'an updated context (same route, new params) is reported',
        );
        await visit('/legacy');
        assert.false(reports.has('posts'), 'an exited level is forgotten');
      });

      test('query params with refreshModel, and route.refresh()', async function (assert) {
        await visit('/posts?sort=desc');
        assert.dom('#posts').hasAttribute('data-sort', 'desc');
        calls.length = 0;
        await visit('/posts?sort=asc');
        assert.deepEqual(
          calls.filter((c) => c.startsWith('posts:model')),
          ['posts:model:asc'],
        );
        assert.strictEqual(
          (this.owner.lookup('controller:posts') as PostsController).sort,
          'asc',
        );
        calls.length = 0;
        await (
          this.owner.lookup('route:posts') as InstanceType<typeof PostsRoute>
        ).refresh();
        assert.deepEqual(
          calls.filter((c) => c.startsWith('posts:model')),
          ['posts:model:asc'],
        );
      });

      test('redirect() in a route', async function (assert) {
        await visit('/old');
        assert.strictEqual(currentURL(), '/posts/2');
        assert.dom('#post').hasAttribute('data-id', '2');
      });

      test('loading substate', async function (assert) {
        const visiting = visit('/slow');
        await waitFor('#slow-loading');
        assert.dom('#slow-loading').exists();
        releaseSlow?.();
        await visiting;
        assert.dom('#slow').hasText('loaded true');
        assert.dom('#slow-loading').doesNotExist();
      });

      test('error substate', async function (assert) {
        await visit('/broken');
        assert.dom('#broken-error').hasText('broken model');
      });

      test('the classic wrapper of a reported level can be invoked outside {{outlet}}', async function (assert) {
        await visit('/posts/1');
        const report = reportsFor(this.owner).get('posts.post');
        if (!proxied) {
          assert.strictEqual(report, undefined);
          return;
        }
        // What an IonRouterOutlet would do to render under the route's owner (engines): invoke the wrapper,
        // which switches owner (`hasSubOwner`) and passes @model/@controller like Ember's outlet.
        const into = document.createElement('div');
        document.querySelector('#ember-testing')?.appendChild(into);
        const result = renderComponent(WrapperHost, {
          owner: this.owner,
          into,
          args: {
            wrapper: report?.wrapper,
            component: report?.component,
            bucket: report?.bucket,
            context: report?.context,
          },
        });
        await renderSettled();
        assert
          .dom(into.querySelector('#post'))
          .hasAttribute('data-id', '1')
          .hasText('Post 1');
        result.destroy();
        into.remove();
      });

      test('a loose .hbs route template renders with the controller as `this`', async function (assert) {
        await visit('/legacy');
        assert.dom('#legacy').hasText('hbs self is the controller / legacy-1');
      });
    },
  );
}

// -----------------------------------------------------------------------------------------------------------------
// Stack scenarios (subset of router-outlet-test.gts) with every route an IonRoute and ManagerRouteSource.
// -----------------------------------------------------------------------------------------------------------------

const log: string[] = [];
const record = (name: string) => (e: Event) => log.push(`${name}:${e.type}`);

const Application = <template>
  <IonApp><IonRouterOutlet /></IonApp>
</template>;

const Home = <template>
  <IonPage
    id="home"
    @onIonViewWillEnter={{record "home"}}
    @onIonViewDidEnter={{record "home"}}
    @onIonViewWillLeave={{record "home"}}
    @onIonViewDidLeave={{record "home"}}
  >
    <IonContent>
      <IonButton id="to-page2" @routerLink="/page2">Page 2</IonButton>
      <IonButton id="to-item-1" @route="item" @model="1">Item 1</IonButton>
      <IonButton id="to-legacy" @routerLink="/legacy">Legacy</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Page2 = <template>
  <IonPage
    id="page2"
    @onIonViewWillEnter={{record "page2"}}
    @onIonViewDidEnter={{record "page2"}}
    @onIonViewWillLeave={{record "page2"}}
    @onIonViewDidLeave={{record "page2"}}
  >
    <IonContent>
      <IonBackButton id="back" @defaultHref="/" />
      <IonButton id="to-page3" @routerLink="/page3">Page 3</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Page3 = <template>
  <IonPage id="page3"><IonContent><IonBackButton
        id="back3"
        @defaultHref="/"
      /></IonContent></IonPage>
</template>;

const Item: TOC<{ Args: { model: { id: string } } }> = <template>
  <IonPage class="item-page" data-id={{@model.id}}>
    <IonContent>
      <span class="item-title">Item {{@model.id}}</span>
      <IonButton class="next" @route="item" @model="2">Next</IonButton>
    </IonContent>
  </IonPage>
</template>;

const LegacyPage = precompileTemplate(
  '<IonPage id="legacy-page"><IonContent><span id="legacy-text">{{this.greeting}} / {{@model.id}}</span></IonContent></IonPage>',
  { strictMode: false },
);

class IndexRoute extends IonRoute {}
class Page2Route extends IonRoute {}
class ItemRoute extends IonRoute {
  model(params: { id: string }) {
    return { id: params.id };
  }
}

function setupStack(context: TestContext) {
  log.length = 0;
  setupRoutes(
    context,
    function () {
      this.route('page2');
      this.route('page3');
      this.route('item', { path: '/item/:id' });
      this.route('legacy');
    },
    {
      'template:application': Application,
      'template:index': Home,
      'template:page2': Page2,
      'template:page3': Page3,
      'template:item': Item,
      'template:legacy': LegacyPage,
      'component:ion-page': IonPage,
      'component:ion-content': IonContent,
      'route:index': IndexRoute,
      'route:page2': Page2Route,
      'route:item': ItemRoute,
      'route:legacy': IonLegacyRoute,
      'controller:legacy': LegacyController,
    },
  );
  setupIonicRouter(context.owner, {
    source: new ManagerRouteSource(context.owner),
  });
}

moduleA(
  'Acceptance | route manager (strategy A) | IonRouterOutlet stack',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupStack(this);
    });

    test('the levels come from the manager, not from lookups', async function (assert) {
      await visit('/item/1');
      const source = ionRouter(this).source;
      assert.true(source instanceof ManagerRouteSource);
      const report = (source as ManagerRouteSource).reportFor('item');
      assert.strictEqual(report?.component, Item);
      assert.deepEqual(report?.context, { id: '1' });
      assert.dom('.item-page[data-id="1"] .item-title').hasText('Item 1');
    });

    test('a level whose route is not an IonRoute falls back to lookups', async function (assert) {
      // `page3` has no route class: Ember generates a classic one, which the IonRoute manager never sees.
      await visit('/page3');
      const source = ionRouter(this).source as ManagerRouteSource;
      assert.strictEqual(source.reportFor('page3'), undefined);
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['page3'],
      );
    });

    test('renders the first page and reveals it', async function (assert) {
      await visit('/');
      assert.strictEqual(pages().length, 1);
      assert
        .dom('#home')
        .exists()
        .hasClass('ion-page')
        .doesNotHaveClass('ion-page-invisible');
      assert.deepEqual(log, ['home:ionViewWillEnter', 'home:ionViewDidEnter']);
    });

    test('a routerLink pushes a page and keeps the previous one hidden', async function (assert) {
      await visit('/');
      log.length = 0;
      await click('#to-page2');
      assert.strictEqual(currentURL(), '/page2');
      assert.strictEqual(pages().length, 2, 'both pages are mounted');
      assert
        .dom('#home')
        .hasClass('ion-page-hidden')
        .hasAttribute('aria-hidden', 'true');
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['page2'],
      );
      assert.deepEqual(log.slice().sort(), [
        'home:ionViewDidLeave',
        'home:ionViewWillLeave',
        'page2:ionViewDidEnter',
        'page2:ionViewWillEnter',
      ]);
      assert.dom('#page2').hasClass('can-go-back');
    });

    test('IonBackButton goes back and keeps the leaving page hidden until the next push', async function (assert) {
      await visit('/');
      await click('#to-page2');
      log.length = 0;
      await click('#back');
      assert.strictEqual(currentURL(), '/');
      // @ionic/react-router keeps a leaf page without params mounted on pop, for browser forward.
      assert.deepEqual(
        pages().map((p) => p.id),
        ['home', 'page2'],
      );
      assert.dom('#page2').hasClass('ion-page-hidden');
      assert.deepEqual(log.slice().sort(), [
        'home:ionViewDidEnter',
        'home:ionViewWillEnter',
        'page2:ionViewDidLeave',
        'page2:ionViewWillLeave',
      ]);
    });

    test('the same route with different params is two views, each with its model', async function (assert) {
      await visit('/item/1');
      await click('.item-page[data-id="1"] .next');
      assert.strictEqual(currentURL(), '/item/2');
      assert.dom('.item-page').exists({ count: 2 });
      assert.dom('.item-page[data-id="1"] .item-title').hasText('Item 1');
      assert.dom('.item-page[data-id="2"] .item-title').hasText('Item 2');
      assert.dom('.item-page[data-id="1"]').hasClass('ion-page-hidden');
    });

    test('browser back (memory history) pops the page', async function (assert) {
      await visit('/');
      await click('#to-page2');
      await click('#to-page3');
      ionRouter(this).history.go(-1);
      await settled();
      assert.strictEqual(currentURL(), '/page2');
      assert.deepEqual(
        pages().map((p) => p.id),
        ['home', 'page2', 'page3'],
        'page3 stays mounted (hidden) for browser forward',
      );
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['page2'],
      );
      await click('#to-page3');
      assert.dom('#page3').exists({ count: 1 }, 'the kept page is reused');
    });

    test('push / replace / goBack through the service', async function (assert) {
      await visit('/');
      const router = ionRouter(this);
      router.push('/page2');
      await settled();
      router.replace('/page3');
      await settled();
      assert.deepEqual(
        pages().map((p) => p.id),
        ['home', 'page3'],
      );
      router.goBack();
      await settled();
      assert.strictEqual(currentURL(), '/');
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['home'],
      );
    });

    test('a loose .hbs route template renders in IonRouterOutlet (strategy B rejects it)', async function (assert) {
      await visit('/');
      await click('#to-legacy');
      assert.strictEqual(currentURL(), '/legacy');
      assert
        .dom('#legacy-text')
        .hasText('hbs self is the controller / legacy-1');
      assert.deepEqual(
        visiblePages().map((p) => p.id),
        ['legacy-page'],
      );
      assert.dom('#home').hasClass('ion-page-hidden');
    });
  },
);

// -----------------------------------------------------------------------------------------------------------------
// Routed tabs (subset of tabs-test.gts) with IonRoute everywhere.
// -----------------------------------------------------------------------------------------------------------------

const TabsApplication = <template>
  <IonApp><IonRouterOutlet id="root" /></IonApp>
</template>;

const Tabs = <template>
  <IonTabs id="tabs-page">
    <IonRouterOutlet id="tabs-outlet" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="tab1" @href="/tabs/tab1"><IonLabel>Tab 1</IonLabel></IonTabButton>
      <IonTabButton @tab="tab2" @href="/tabs/tab2"><IonLabel>Tab 2</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>;

const Tab1 = <template>
  <IonPage
    id="tab1"
    @onIonViewWillLeave={{record "tab1"}}
    @onIonViewWillEnter={{record "tab1"}}
  >
    <IonContent>
      <IonButton id="to-child" @routerLink="/tabs/tab1/child">Child</IonButton>
      <IonButton id="to-other" @routerLink="/other">Other</IonButton>
    </IonContent>
  </IonPage>
</template>;

const Tab1Child = <template>
  <IonPage id="tab1-child"><IonContent><IonBackButton
        id="child-back"
        @defaultHref="/tabs/tab1"
      /></IonContent></IonPage>
</template>;

const Tab2 = <template>
  <IonPage id="tab2"><IonContent>Tab 2</IonContent></IonPage>
</template>;

const Other = <template>
  <IonPage id="other"><IonContent><IonBackButton
        id="other-back"
        @defaultHref="/tabs/tab1"
      /></IonContent></IonPage>
</template>;

class TabsRoute extends IonRoute {}
class Tab1Route extends IonRoute {}
class Tab1ChildRoute extends IonRoute {}
class Tab2Route extends IonRoute {}
class OtherRoute extends IonRoute {}

const tabButton = (tab: string) => `#tab-button-${tab}`;
const rootPageNames = (list: HTMLElement[]) =>
  list.map((p) => (p.querySelector(':scope > ion-tabs') ? 'tabs-page' : p.id));

moduleA(
  'Acceptance | route manager (strategy A) | routed tabs',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      log.length = 0;
      setupRoutes(
        this,
        function () {
          this.route('tabs', function () {
            this.route('tab1');
            this.route('tab1-child', { path: 'tab1/child' });
            this.route('tab2');
          });
          this.route('other');
        },
        {
          'template:application': TabsApplication,
          'template:tabs': Tabs,
          'template:tabs/tab1': Tab1,
          'template:tabs/tab1-child': Tab1Child,
          'template:tabs/tab2': Tab2,
          'template:other': Other,
          'route:tabs': TabsRoute,
          'route:tabs/tab1': Tab1Route,
          'route:tabs/tab1-child': Tab1ChildRoute,
          'route:tabs/tab2': Tab2Route,
          'route:other': OtherRoute,
        },
      );
      setupIonicRouter(this.owner, {
        source: new ManagerRouteSource(this.owner),
      });
    });

    test('a nested outlet renders the child route inside the tabs page', async function (assert) {
      await visit('/tabs/tab1');
      assert.deepEqual(rootPageNames(visiblePages('#root')), ['tabs-page']);
      assert.deepEqual(
        visiblePages('#tabs-outlet').map((p) => p.id),
        ['tab1'],
      );
      assert.dom(tabButton('tab1')).hasClass('tab-selected');
      const source = ionRouter(this).source as ManagerRouteSource;
      assert.strictEqual(source.reportFor('tabs')?.component, Tabs);
      assert.strictEqual(source.reportFor('tabs.tab1')?.component, Tab1);
    });

    test('a tab button switches tabs and keeps the other tab mounted', async function (assert) {
      await visit('/tabs/tab1');
      await click(tabButton('tab2'));
      assert.strictEqual(currentURL(), '/tabs/tab2');
      assert.deepEqual(
        pages('#tabs-outlet').map((p) => p.id),
        ['tab1', 'tab2'],
      );
      assert.deepEqual(
        visiblePages('#tabs-outlet').map((p) => p.id),
        ['tab2'],
      );
      assert.strictEqual(pages('#root').length, 1);
      assert.strictEqual(ionRouter(this).routeInfo.tab, 'tab2');
    });

    test('going back to a tab restores its last page', async function (assert) {
      await visit('/tabs/tab1');
      await click('#to-child');
      await click(tabButton('tab2'));
      await click(tabButton('tab1'));
      assert.strictEqual(currentURL(), '/tabs/tab1/child');
      assert.deepEqual(
        visiblePages('#tabs-outlet').map((p) => p.id),
        ['tab1-child'],
      );
    });

    test('back inside a tab pops the tab stack', async function (assert) {
      await visit('/tabs/tab1');
      await click('#to-child');
      await click('#child-back');
      assert.strictEqual(currentURL(), '/tabs/tab1');
      assert.deepEqual(
        visiblePages('#tabs-outlet').map((p) => p.id),
        ['tab1'],
      );
      // Kept hidden for browser forward (@ionic/react-router), until the next push.
      assert.dom('#tab1-child').hasClass('ion-page-hidden');
    });

    test('leaving the tabs keeps them alive; back shows the same tab', async function (assert) {
      await visit('/tabs/tab1');
      log.length = 0;
      await click('#to-other');
      assert.deepEqual(rootPageNames(visiblePages('#root')), ['other']);
      assert
        .dom('#tab1')
        .doesNotExist(
          'the out-of-scope tab outlet unmounts its pages (React: handleOutOfScopeOutlet)',
        );
      assert.deepEqual(log, ['tab1:ionViewWillLeave']);
      log.length = 0;
      await click('#other-back');
      assert.strictEqual(currentURL(), '/tabs/tab1');
      assert.deepEqual(rootPageNames(visiblePages('#root')), ['tabs-page']);
      assert.deepEqual(
        visiblePages('#tabs-outlet').map((p) => p.id),
        ['tab1'],
      );
      assert.deepEqual(log, ['tab1:ionViewWillEnter']);
    });
  },
);
