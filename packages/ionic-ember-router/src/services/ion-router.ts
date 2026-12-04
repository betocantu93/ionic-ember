/**
 * `service:ion-router`: the Ionic side of the Ember router (DESIGN 9.6). It listens to `RouterService`, records
 * every navigation in a `LocationHistory` (port of @ionic/vue-router), keeps one view stack per `IonRouterOutlet`,
 * and runs the page transitions. It also implements the navigation contract of `ionic-ember` (`NavContextState`),
 * so `IonButton @routerLink`, `IonBackButton`, `IonTabs` and `useIonRouter` work through it.
 *
 * Sources: `IONIC/packages/vue-router/src/router.ts` (navigation), `IONIC/packages/vue/src/components/IonRouterOutlet.ts`
 * (`setupViewItem`, `handlePageTransition`, swipe back), `IONIC/packages/react-router/src/ReactRouter/StackManager.tsx`
 * (root navigation, out-of-scope outlets).
 */
import Service, { service } from '@ember/service';
import { getOwner } from '@ember/owner';
import type Owner from '@ember/owner';
import { tracked } from '@glimmer/tracking';
import { cancel, later, next, schedule } from '@ember/runloop';
import { buildWaiter } from '@ember/test-waiters';
import type RouterService from '@ember/routing/router-service';
import type Transition from '@ember/routing/transition';
import { overlayAnchor, setNavContext } from 'ionic-ember';
import type {
  AnimationBuilder,
  IonRouterApi,
  NavContextState,
  PageRegistration,
  RouteAction,
  RouteInfo,
  RouteTarget,
  RouterDirection,
  RouterOptions,
} from 'ionic-ember';
import {
  canGoBack,
  createHistoryState,
  handleHistoryChange,
  planChangeTab,
  planNavigateBack,
  planReplace,
  planResetTab,
  setCurrentTab,
  type HistoryState,
  type NavigationPlan,
} from '../core/history-change.ts';
import {
  splitUrl,
  type ResolvedLevel,
  type RouteDirection,
  type RouteParams,
} from '../core/route-info.ts';
import { ViewStacks } from '../core/view-stacks.ts';
import { ViewItem, viewKey } from '../core/view-item.ts';
import { resolveTo } from '../core/resolve-to.ts';
import {
  hidePage,
  isViewVisible,
  lifecycle,
  showPage,
  transitionPages,
  type RouterOutletLike,
} from '../core/transition.ts';
import type { HistoryAdapter } from '../history/adapter.ts';
import { EmberHistoryAdapter } from '../history/ember.ts';
import {
  installHistoryAwareNavigation,
  type IndexedLocation,
} from '../upstream/history-aware-navigation.ts';

// EXPERIMENT: stands for an Ember that ships docs/rfcs/02.
installHistoryAwareNavigation();
import {
  isReplace,
  locationType,
  lookupRoute,
  lookupRouteTemplate,
} from '../private/ember.ts';
import { LookupRouteSource, chainOf, ownParams } from '../sources/lookup.ts';
import type { EmberRouteInfoLike, RouteSource } from '../sources/source.ts';
import IonRouterOutlet from '../components/ion-router-outlet.gts';

/** `parentKey` of an outlet that renders the first level under `application`. */
export const ROOT_PARENT = 'application';
/**
 * React's `VIEW_UNMOUNT_DELAY_MS`: an out-of-scope outlet unmounts its views after this long, so the parent's
 * leaving page keeps its content during the MD back transition (200 ms).
 */
export const VIEW_UNMOUNT_DELAY_MS = 250;
/** How long an entering view may take to render its IonPage before it counts as page-less (React's). */
export const ION_PAGE_WAIT_TIMEOUT_MS = 300;
const MARKER_ATTR = 'data-ion-view';

export interface OutletOptions {
  /** Overrides the parent detection: render the children of this route name. */
  parentRoute?: () => string | undefined;
  animation?: () => AnimationBuilder | undefined;
}

/** One rendered `IonRouterOutlet`. */
export class OutletRegistration {
  readonly id: string;
  readonly options: OutletOptions;
  el: RouterOutletLike | undefined;
  /** Key of the view this outlet is rendered in (`ROOT_PARENT` for the root outlet); known once connected. */
  parentKey: string | undefined;
  /** The view this outlet shows now. */
  activeViewId: string | undefined;
  /** The view the current navigation shows in this outlet. */
  enteringViewId: string | undefined;
  /** The outlet's parent view left; its active page got will/did-leave already. */
  leftWithParent = false;
  /** Out of scope since the last navigation (React's `wasInScope`, inverted). */
  outOfScope = false;
  /** Deferred unmount of the views of an out-of-scope outlet (React's `outOfScopeUnmountTimeout`). */
  outOfScopeTimer: ReturnType<typeof later> | undefined;
  /** Waiting for the entering view's IonPage (React's `ionPageWaitTimeout`). */
  ionPageWait: ReturnType<typeof later> | undefined;
  pendingTransition = false;
  /** Transitions of this outlet run one after the other, each reading the state as it is when it starts. */
  queue: Promise<void> = Promise.resolve();

  constructor(id: string, options: OutletOptions) {
    this.id = id;
    this.options = options;
  }
}

export interface IonRouterSetupOptions {
  source?: RouteSource;
  history?: HistoryAdapter;
}

let outletCounter = 0;

/** Lets `settled()` wait for page transitions (commit animations, the first page's reveal frame). */
const waiter = buildWaiter('ionic-ember-router:page-transition');

export default class IonRouterService extends Service implements IonRouterApi {
  @service('router') declare emberRouter: RouterService;

  /** The current Ionic route info (tracked). */
  @tracked routeInfo: RouteInfo = { id: '', pathname: '', search: '' };

  readonly state: HistoryState = createHistoryState();
  readonly viewStacks: ViewStacks;
  history!: HistoryAdapter;
  source!: RouteSource;

  #staged: RouteParams | undefined;
  #levels: ResolvedLevel[] = [];
  /** Views whose wait for an IonPage ran out (`#waitForIonPage`). */
  #pageless = new WeakSet<ViewItem>();
  #outlets = new Map<string, OutletRegistration>();
  #views = new Map<string, ViewItem>();
  #transitionCount = 0;
  #skipTransition = false;
  /**
   * Pages already swapped before Ember reported the navigation: a completed swipe back, or a preview (`#preview`)
   * of a navigation whose model hooks were still running.
   */
  #swipe:
    | {
        entering: ViewItem;
        leaving: ViewItem;
        outlet?: OutletRegistration;
        preview?: 'back' | 'forward';
      }
    | undefined;
  /** The transition Ember started and has not reported yet. */
  #pending: Transition | undefined;
  /** A loading substate shown as the entering page of a navigation whose model hooks are running. */
  #provisional: Provisional | undefined;
  #configured = false;
  #started = false;
  #onWillChange = (transition: Transition) => this.#routeWillChange(transition);
  #onDidChange = (transition: Transition) => this.#routeDidChange(transition);
  #onHardwareBack = (event: Event) => {
    (
      event as CustomEvent<{
        register(priority: number, handler: (next: () => void) => void): void;
      }>
    ).detail.register(0, (processNextHandler) => {
      this.nativeBack();
      processNextHandler();
    });
  };

  constructor(owner: Owner) {
    super(owner);
    this.viewStacks = new ViewStacks((pathname) => this.#resolveKeys(pathname));
  }

  /** Called by `setupIonicRouter` (once): history adapter, route source, listeners, nav context. */
  configure(options: IonRouterSetupOptions = {}): void {
    if (this.#configured) return;
    this.#configured = true;
    const owner = getOwner(this) as Owner;
    this.source =
      options.source ??
      new LookupRouteSource(owner, (name, models) =>
        this.emberRouter.urlFor(name, ...models),
      );
    this.history = options.history ?? this.#defaultHistory(owner);
    this.emberRouter.on('routeWillChange', this.#onWillChange);
    this.emberRouter.on('routeDidChange', this.#onDidChange);
    if (typeof document !== 'undefined')
      document.addEventListener('ionBackButton', this.#onHardwareBack);
    setNavContext(owner, this.navContext);
    // The first transition may have finished before anything looked this service up.
    if (this.emberRouter.currentRoute) this.#routeDidChange(undefined);
  }

  willDestroy(): void {
    super.willDestroy();
    if (!this.#configured) return;
    this.emberRouter.off('routeWillChange', this.#onWillChange);
    this.emberRouter.off('routeDidChange', this.#onDidChange);
    if (typeof document !== 'undefined')
      document.removeEventListener('ionBackButton', this.#onHardwareBack);
    setNavContext(getOwner(this) as Owner, undefined);
  }

  #defaultHistory(owner: Owner): HistoryAdapter {
    const main = owner.lookup('router:main') as unknown as {
      location: IndexedLocation;
    };
    return new EmberHistoryAdapter(
      () => main.location,
      locationType(main) === 'none' || typeof window === 'undefined',
    );
  }

  // -------------------------------------------------------------------------------------------------------------
  // IonRouterApi (@ionic/react's UseIonRouterResult + @ionic/vue's additions)
  // -------------------------------------------------------------------------------------------------------------

  push = (
    to: string | RouteTarget,
    direction: RouterDirection | 'none' = 'forward',
    action: RouteAction = 'push',
    options?: RouterOptions,
    animation?: AnimationBuilder,
  ): void => {
    this.#navigate(this.#url(to), direction, action, animation, options);
  };

  /** Vue: `navigate(location, 'none', 'replace')`. */
  replace = (to: string | RouteTarget, animation?: AnimationBuilder): void => {
    this.#navigate(this.#url(to), 'none', 'replace', animation);
  };

  navigate = (
    to: string | RouteTarget,
    direction: RouterDirection | 'none' = 'forward',
    action: RouteAction = 'push',
    animation?: AnimationBuilder,
  ): void => {
    this.#navigate(this.#url(to), direction, action, animation);
  };

  goBack = (animation?: AnimationBuilder): void => {
    this.#navigateBack(undefined, animation);
  };

  back = (animation?: AnimationBuilder): void => {
    this.#navigateBack(undefined, animation);
  };

  /** Vue's `goForward`. */
  forward = (animation?: AnimationBuilder): void => {
    this.#staged = {
      routeAction: 'push',
      routeDirection: 'forward',
      routeAnimation: animation,
    };
    this.history.go(1);
  };

  /** React's `handleNavigateRoot`: a replace with direction root; every other view is unmounted. */
  navigateRoot = (
    to: string | RouteTarget,
    animation?: AnimationBuilder,
  ): void => {
    this.#navigate(this.#url(to), 'root', 'replace', animation);
  };

  canGoBack = (deep = 1): boolean => canGoBack(this.state, deep);

  /** The browser's back, for the hardware back button. */
  nativeBack = (): void => {
    if (this.#cancelPending()) return;
    this.history.go(-1);
  };

  // -------------------------------------------------------------------------------------------------------------
  // NavContextState for ionic-ember
  // -------------------------------------------------------------------------------------------------------------

  get navContext(): NavContextState {
    // eslint-disable-next-line @typescript-eslint/no-this-alias
    const service = this;
    return {
      hasIonicRouter: () => true,
      get routeInfo() {
        return service.routeInfo;
      },
      navigate: (path, direction, action, animation, options, tab) =>
        service.#navigate(
          path,
          direction ?? 'forward',
          action ?? 'push',
          animation,
          options,
          tab,
        ),
      goBack: (defaultHref, animation) =>
        service.#navigateBack(
          typeof defaultHref === 'string' ? defaultHref : defaultHref?.pathname,
          animation,
        ),
      setCurrentTab: (tab) => service.#setCurrentTab(tab),
      changeTab: (tab, path) =>
        service.#run(planChangeTab(service.state, tab, path, service.#staged)),
      resetTab: (tab, originalHref) =>
        service.#run(planResetTab(service.state, tab, originalHref)),
      resolveHref: (target) => service.#hrefFor(target),
      resolveRelative: (to, from) => service.#resolveRelative(to, from),
      formatHref: (url) => service.#formatHref(url),
      registerIonPage: (page) => service.registerIonPage(page),
      isInOutlet: (page) => markerFor(page) !== undefined,
      router: service,
      routerOutlet: IonRouterOutlet,
    };
  }

  #url(to: string | RouteTarget): string {
    return typeof to === 'string' ? to : this.#hrefFor(to);
  }

  /** Route name + models + query → app URL (no rootURL, no `#`), usable as `href` and for `transitionTo`. */
  #hrefFor(target: RouteTarget): string {
    const models = target.models ?? [];
    const args: unknown[] = [...models];
    if (target.query) args.push({ queryParams: target.query });
    const url = this.emberRouter.urlFor(target.route, ...(args as []));
    return this.#toAppUrl(url);
  }

  /** React Router's `<Link to>`: `to` resolves against the URLs matched by the route `from` is rendered in. */
  #resolveRelative(to: string, from: Element): string {
    const pathnames = this.#viewContaining(from)?.level.routePathnames ?? ['/'];
    return resolveTo(
      to,
      pathnames.map((p) => this.#toAppUrl(p)),
      this.routeInfo.pathname,
    );
  }

  /** App URL → what the browser shows: Ember's location adds the `rootURL`, or `#` on the hash location. */
  #formatHref(url: string): string {
    const location = this.emberRouter.location as unknown;
    if (
      location &&
      typeof location === 'object' &&
      typeof (location as { formatURL?: unknown }).formatURL === 'function'
    )
      return (location as { formatURL(url: string): string }).formatURL(url);
    return url;
  }

  #toAppUrl(url: string): string {
    let out = url.startsWith('#') ? url.slice(1) : url;
    const root = this.emberRouter.rootURL ?? '/';
    if (root !== '/' && out.startsWith(root))
      out = '/' + out.slice(root.length);
    return out;
  }

  /** Vue's `handleNavigate`: stage the Ionic params, then push or replace through Ember. */
  #navigate(
    path: string,
    direction: RouteDirection,
    action: RouteAction,
    animation?: AnimationBuilder,
    options?: RouterOptions,
    tab?: string,
  ): void {
    const url = this.#toAppUrl(path);
    if (url === (this.emberRouter.currentURL ?? '')) {
      // Ember does not transition to the URL it is on: nothing would claim the params.
      this.#staged = undefined;
      return;
    }
    if (action === 'replace') {
      const plan = planReplace(this.state, url, animation);
      if (plan) {
        this.#run(plan);
        return;
      }
    }
    this.#staged = {
      routeAction: action,
      routeDirection: direction,
      routeAnimation: animation,
      routeOptions: options,
      tab,
    };
    // React's `navigate(path, { replace: routeAction === 'replace' })`: a `pop` pushes a new entry (Vue replaces).
    if (action === 'replace') void this.emberRouter.replaceWith(url);
    else void this.emberRouter.transitionTo(url);
  }

  #navigateBack(defaultHref?: string, animation?: AnimationBuilder): void {
    if (this.#cancelPending()) return;
    const plan = planNavigateBack(
      this.state,
      defaultHref ? this.#toAppUrl(defaultHref) : undefined,
      animation,
    );
    if (plan.type === 'none') this.#skipTransition = false;
    this.#run(plan);
  }

  #run(plan: NavigationPlan): void {
    switch (plan.type) {
      case 'none':
        return;
      case 'back':
        this.#staged = plan.params;
        this.history.go(-1);
        return;
      case 'go':
        if (plan.params) this.#staged = plan.params;
        this.history.go(plan.delta);
        return;
      case 'replace':
        this.#staged = plan.params;
        void this.emberRouter.replaceWith(this.#toAppUrl(plan.url));
        return;
      case 'push':
        this.#staged = plan.params;
        void this.emberRouter.transitionTo(this.#toAppUrl(plan.url));
        return;
    }
  }

  #setCurrentTab(tab: string): void {
    const ri = setCurrentTab(this.state, tab, (other) =>
      sameTabBar(tab, other),
    );
    const current = this.routeInfo;
    if (
      !ri ||
      ri.id !== current.id ||
      (ri.tab === current.tab && ri.pushedByRoute === current.pushedByRoute)
    )
      return;
    // Tab bars call this while rendering (from a modifier that reads routeInfo): update after render.
    schedule('afterRender', () => {
      if (this.routeInfo.id === ri.id) this.routeInfo = ri;
    });
  }

  // -------------------------------------------------------------------------------------------------------------
  // Ember router events
  // -------------------------------------------------------------------------------------------------------------

  #routeWillChange(transition: Transition): void {
    // Entering a loading/error substate: Ember fires routeWillChange with `isIntermediate` (after the substate is set
    // up) and no routeDidChange. It is not a navigation; the real transition is still pending (R13).
    if ((transition as { isIntermediate?: boolean }).isIntermediate) return;
    const count = ++this.#transitionCount;
    this.#pending = transition;
    if (this.#started) next(() => this.#preview(transition, count));
    // An aborted transition that no other transition replaces gives its staged params back (Vue:
    // `discardStagedStateFor`). A redirect starts a new transition, which bumps the count.
    transition.catch?.(() => {
      next(() => {
        if (this.isDestroying || count !== this.#transitionCount) return;
        this.#staged = undefined;
        this.history.discardPending?.(transition);
        this.#cancelSwipe();
        this.#takeBackProvisional();
      });
    });
  }

  #routeDidChange(transition: Transition | undefined): void {
    if (!this.#configured || this.isDestroying) return;
    if (this.#pending === transition) this.#pending = undefined;
    if (transition?.isAborted) {
      // Ember reports an abort as a transition back to the current route, whose count supersedes the aborted
      // one's in `#routeWillChange`'s catch: undo the preview here.
      if (!this.#pending) {
        this.history.discardPending?.(transition);
        if (this.#swipe?.preview) this.#cancelSwipe();
        this.#takeBackProvisional();
      }
      return;
    }
    const to = (transition ? transition.to : this.emberRouter.currentRoute) as
      EmberRouteInfoLike | null | undefined;
    if (!to) return;
    this.#started = true;

    const url = this.emberRouter.currentURL ?? '';
    const { pathname, search } = splitUrl(url);
    const staged = this.#staged;
    this.#staged = undefined;

    const nav = this.history.read({
      transition,
      url: pathname + search,
      replace: isReplace(transition) || staged?.routeAction === 'replace',
    });

    const params: Record<string, unknown> = {};
    for (const info of chainOf(to)) Object.assign(params, ownParams(info));

    const result = handleHistoryChange(this.state, {
      location: { pathname, search, params, routeName: to.name },
      staged,
      position: nav.position,
      action: nav.action,
      direction: nav.direction,
      delta: nav.delta,
    });

    if (result.type === 'redirect') {
      this.#staged = result.params;
      void this.emberRouter.replaceWith(result.url);
      return;
    }

    this.#levels = this.source.resolve(to);
    if (result.type === 'changed') this.routeInfo = result.routeInfo;
    this.#setupOutlets();
    // A loading page its outlet did not get to show, or whose outlet the navigation left: nothing replaces it.
    const provisional = this.#provisional;
    if (
      provisional &&
      (provisional.outlet.outOfScope ||
        provisional.outlet.activeViewId !== provisional.view.id)
    ) {
      this.#removeProvisional(provisional.view);
    }
  }

  // -------------------------------------------------------------------------------------------------------------
  // Preview: pages move before Ember's model hooks finish (ROUTER-REQUIREMENTS.md R6, R13)
  // -------------------------------------------------------------------------------------------------------------

  /**
   * Ember reports a navigation once every model hook resolved; React shows the next page at once. When a
   * transition is still running one run loop after it started, start the page transition now: to a view that is
   * mounted (back, browser back or forward, a kept page), animate to it; to a new view, show the loading substate
   * Ember entered, when it has a route template. Once Ember reports the navigation, the real page takes over
   * without a second animation. Replaces, root and tab navigations are not previewed.
   */
  #preview(transition: Transition, count: number): void {
    if (
      this.isDestroying ||
      count !== this.#transitionCount ||
      this.#pending !== transition ||
      transition.isAborted ||
      this.#skipTransition ||
      this.#provisional
    )
      return;
    const to = transition.to as EmberRouteInfoLike | null | undefined;
    if (!to) return;
    const staged = this.#staged;
    const delta = this.history.pendingTraversal?.(transition);
    if (
      delta === undefined &&
      (staged?.routeAction === 'replace' || isReplace(transition))
    )
      return;
    const direction =
      staged?.routeDirection ??
      (delta !== undefined && delta < 0 ? 'back' : 'forward');
    if (direction !== 'back' && direction !== 'forward') return;
    const chain = chainOf(to);
    const keys = chain.map((info) => viewKey(info.name, ownParams(info)));
    const names = chain.map((info) => info.name);
    const inTarget = (parentKey: string | undefined) =>
      parentKey === ROOT_PARENT ||
      (parentKey !== undefined &&
        (keys.includes(parentKey) ||
          (parentKey.startsWith('name:') &&
            names.includes(parentKey.slice(5)))));
    const outlets = [...this.#outlets.values()]
      .filter((o) => o.el && !o.outOfScope && inTarget(o.parentKey))
      .sort((a, b) => this.#depthOf(a) - this.#depthOf(b));
    const animation = staged?.routeAnimation;
    for (const outlet of outlets) {
      const active = outlet.activeViewId
        ? this.#views.get(outlet.activeViewId)
        : undefined;
      if (!active?.ionPageElement || !isViewVisible(active.ionPageElement))
        continue;
      // This outlet keeps its view: the change is further down.
      if (keys.includes(active.key)) continue;
      const target = this.viewStacks
        .getViewStack(outlet.id)
        ?.find((v) => keys.includes(v.key) && v.mount && v.ionPageElement);
      if (target) {
        this.#previewPages(outlet, target, active, direction, animation);
      } else {
        this.#previewLoading(outlet, active, names, direction, animation);
      }
      return;
    }
  }

  /** Animate to a mounted view; Ember's report then only does the bookkeeping, as after a swipe back. */
  #previewPages(
    outlet: OutletRegistration,
    entering: ViewItem,
    leaving: ViewItem,
    direction: 'back' | 'forward',
    animation: AnimationBuilder | undefined,
  ): void {
    this.#skipTransition = true;
    this.#swipe = { entering, leaving, outlet, preview: direction };
    const outletEl = outlet.el!;
    void this.#enqueue(outlet, () =>
      transitionPages(
        outletEl,
        entering.ionPageElement!,
        hideIfInstant(outletEl, leaving.ionPageElement),
        {
          direction,
          showGoBack: direction === 'back' ? canGoBack(this.state, 2) : true,
          animationBuilder: animation ?? outlet.options.animation?.(),
          instant: isInsidePageContent(outletEl),
        },
      ),
    );
  }

  /**
   * Show a loading template as the entering page of the outlet that renders the new view: the loading substate
   * Ember entered (`currentRouteName`, R13) when it renders in this outlet, else the first template found with
   * Ember's substate names for this level, `<route>_loading` (or `-loading`) then `<parent>.loading`. Ember only
   * creates substate routes when the resolver sets `moduleBasedResolver` (not ember-strict-application-resolver
   * 0.1.1), so the templates are looked up here either way.
   */
  #previewLoading(
    outlet: OutletRegistration,
    previous: ViewItem,
    chain: string[],
    direction: 'back' | 'forward',
    animation: AnimationBuilder | undefined,
  ): void {
    const parentName = routeNameOfKey(outlet.parentKey);
    if (parentName === undefined) return;
    const candidates: string[] = [];
    const entered = this.emberRouter.currentRouteName;
    if (entered && /(^|[._])loading$/.test(entered)) {
      const dot = entered.lastIndexOf('.');
      if ((dot === -1 ? 'application' : entered.slice(0, dot)) === parentName)
        candidates.push(entered);
    }
    const level = chain[chain.indexOf(parentName) + 1];
    if (level) candidates.push(`${level}_loading`, `${level}-loading`);
    candidates.push(
      parentName === 'application' ? 'loading' : `${parentName}.loading`,
    );
    const owner = getOwner(this) as Owner;
    let name: string | undefined;
    let route: ReturnType<typeof lookupRoute>;
    let component: object | undefined;
    for (const candidate of candidates) {
      route = lookupRoute(owner, candidate);
      try {
        component = lookupRouteTemplate(owner, candidate, route);
      } catch {
        component = undefined;
      }
      if (component) {
        name = candidate;
        break;
      }
    }
    if (!name || !component) return;
    const view = this.viewStacks.createViewItem(
      outlet.id,
      {
        name,
        paramValues: {},
        pathname: '',
        component,
        model: undefined,
        controller: route?.controller,
        owner,
        isLeaf: true,
      },
      this.routeInfo,
    );
    view.provisional = true;
    view.mount = true;
    this.viewStacks.add(view);
    this.#views.set(view.id, view);
    const provisional: Provisional = { outlet, view, previous, direction };
    this.#provisional = provisional;
    view.registerCallback = () => {
      view.registerCallback = undefined;
      void this.#enqueue(outlet, async () => {
        const previousEl = previous.ionPageElement;
        if (
          this.#provisional !== provisional ||
          !view.ionPageElement ||
          !previousEl ||
          outlet.activeViewId !== previous.id
        )
          return;
        outlet.activeViewId = view.id;
        const outletEl = outlet.el!;
        await transitionPages(
          outletEl,
          view.ionPageElement,
          hideIfInstant(outletEl, previousEl),
          {
            direction,
            showGoBack: true,
            animationBuilder: animation ?? outlet.options.animation?.(),
            instant: isInsidePageContent(outletEl),
          },
        );
      });
    };
  }

  /**
   * Back on a loading page: the navigation it stands for is not done, so back cancels it. A browser traversal
   * already moved the URL: move the history back, which supersedes the transition.
   */
  #cancelPending(): boolean {
    const pending = this.#pending;
    if (!this.#provisional || !pending) return false;
    const delta = this.history.pendingTraversal?.(pending);
    if (delta !== undefined) {
      this.#takeBackProvisional();
      this.history.go(-delta);
    } else {
      pending.abort();
    }
    return true;
  }

  /** The navigation was aborted: animate back to the page the loading page covered. */
  #takeBackProvisional(): void {
    const provisional = this.#provisional;
    if (!provisional) return;
    const { outlet, view, previous, direction } = provisional;
    void this.#enqueue(outlet, async () => {
      if (this.#provisional !== provisional) return;
      const loadingEl = view.ionPageElement;
      const previousEl = previous.ionPageElement;
      if (outlet.activeViewId === view.id && loadingEl && previousEl) {
        outlet.activeViewId = previous.id;
        await transitionPages(outlet.el!, previousEl, loadingEl, {
          direction: direction === 'back' ? 'forward' : 'back',
          showGoBack: canGoBack(this.state),
        });
      }
      this.#removeProvisional(view);
    });
  }

  #removeProvisional(view: ViewItem): void {
    if (this.#provisional?.view === view) this.#provisional = undefined;
    view.registerCallback = undefined;
    view.reset();
    this.viewStacks.remove(view, view.outletId);
    this.#views.delete(view.id);
  }

  #resolveKeys(pathname: string): string[] | undefined {
    try {
      const root = this.emberRouter.rootURL ?? '/';
      const info = this.emberRouter.recognize(
        root.replace(/\/$/, '') + pathname,
      ) as EmberRouteInfoLike | null;
      if (!info) return undefined;
      return chainOf(info).map((i) => viewKey(i.name, ownParams(i)));
    } catch {
      return undefined;
    }
  }

  // -------------------------------------------------------------------------------------------------------------
  // Outlets
  // -------------------------------------------------------------------------------------------------------------

  registerOutlet(options: OutletOptions = {}): OutletRegistration {
    const outlet = new OutletRegistration(`outlet-${++outletCounter}`, options);
    this.#outlets.set(outlet.id, outlet);
    return outlet;
  }

  /** The outlet element is in the DOM: find which level it renders, then show it. */
  connectOutlet(outlet: OutletRegistration, el: RouterOutletLike): void {
    outlet.el = el;
    (el as unknown as HTMLIonRouterOutletElement).swipeHandler = {
      canStart: () => this.#canStartSwipe(outlet),
      onStart: () => this.#onSwipeStart(outlet),
      onEnd: (shouldContinue: boolean) =>
        this.#onSwipeEnd(outlet, shouldContinue),
    };
    // After render: the parent page may register in this same render, and the stack is tracked state that this
    // render already read.
    schedule('afterRender', () => {
      if (this.isDestroying || !this.#outlets.has(outlet.id)) return;
      outlet.parentKey = this.#parentKeyOf(outlet, el);
      if (this.#started) this.#setupViewItem(outlet);
      if (outlet.pendingTransition) {
        outlet.pendingTransition = false;
        void this.#handlePageTransition(outlet);
      }
    });
  }

  unregisterOutlet(outlet: OutletRegistration): void {
    this.#outlets.delete(outlet.id);
    if (outlet.outOfScopeTimer) cancel(outlet.outOfScopeTimer);
    outlet.outOfScopeTimer = undefined;
    if (outlet.ionPageWait) cancel(outlet.ionPageWait);
    for (const view of this.viewStacks.getViewStack(outlet.id) ?? [])
      this.#views.delete(view.id);
    this.viewStacks.clear(outlet.id);
    if (outlet.el)
      (outlet.el as unknown as HTMLIonRouterOutletElement).swipeHandler =
        undefined;
  }

  /** Mounted views of an outlet (tracked), for its `{{#each}}`. */
  viewsOf(outlet: OutletRegistration): ViewItem[] {
    return this.viewStacks.getChildrenToRender(outlet.id);
  }

  #parentKeyOf(outlet: OutletRegistration, el: HTMLElement): string {
    const override = outlet.options.parentRoute?.();
    if (override) return `name:${override}`;
    return this.#viewContaining(el)?.key ?? ROOT_PARENT;
  }

  /**
   * The nearest view `el` is rendered in: a view's root element sits in its outlet after the view's marker, whether
   * it is an IonPage or not (a bare nested outlet, IonTabs, a page-less template). A presented inline modal or
   * popover sits under `ion-app`: continue from where it is rendered.
   */
  #viewContaining(el: Element): ViewItem | undefined {
    for (let node: Element | null = el; node;) {
      const id = viewMarkerBefore(node);
      const view = id ? this.#views.get(id) : undefined;
      if (view) return view;
      const anchor = overlayAnchor(node);
      node =
        anchor && node.parentElement !== anchor ? anchor : node.parentElement;
    }
    return undefined;
  }

  /** The level an outlet renders for the current route; `undefined` when it is out of scope. */
  #levelFor(outlet: OutletRegistration): ResolvedLevel | undefined {
    const parent = outlet.parentKey;
    if (parent === undefined) return undefined;
    if (parent === ROOT_PARENT) return this.#levels[0];
    const index = parent.startsWith('name:')
      ? this.#levels.findIndex((l) => l.name === parent.slice(5))
      : this.#levels.findIndex(
          (l) => viewKey(l.name, l.paramValues) === parent,
        );
    return index >= 0 ? this.#levels[index + 1] : undefined;
  }

  #depthOf(outlet: OutletRegistration): number {
    const parent = outlet.parentKey;
    if (parent === ROOT_PARENT) return -1;
    if (parent === undefined) return Infinity;
    const index = this.#levels.findIndex((l) =>
      parent.startsWith('name:')
        ? l.name === parent.slice(5)
        : viewKey(l.name, l.paramValues) === parent,
    );
    return index >= 0 ? index : Infinity;
  }

  #setupOutlets(): void {
    const outlets = [...this.#outlets.values()]
      .filter((o) => o.parentKey !== undefined)
      .sort((a, b) => this.#depthOf(a) - this.#depthOf(b));
    for (const outlet of outlets) this.#setupViewItem(outlet);
  }

  /** Port of Vue's `setupViewItem`. */
  #setupViewItem(outlet: OutletRegistration): void {
    const level = this.#levelFor(outlet);
    if (!level) {
      this.#leaveWithParent(outlet);
      return;
    }
    outlet.outOfScope = false;
    // Back in scope before the deferred unmount ran: keep the views (React cancels its timeout).
    if (outlet.outOfScopeTimer) {
      cancel(outlet.outOfScopeTimer);
      outlet.outOfScopeTimer = undefined;
    }
    const key = viewKey(level.name, level.paramValues);
    let view = this.viewStacks.findViewItemByKey(key, outlet.id);
    if (!view) {
      view = this.viewStacks.createViewItem(outlet.id, level, this.routeInfo);
      this.viewStacks.add(view);
      this.#views.set(view.id, view);
    }
    if (view.model !== level.model) view.model = level.model;
    outlet.enteringViewId = view.id;

    if (!view.mount || !view.ionPageElement) {
      const entering = view;
      entering.mount = true;
      entering.registerCallback = () => {
        entering.registerCallback = undefined;
        void this.#handlePageTransition(outlet);
      };
      this.#waitForIonPage(outlet, entering);
    } else {
      void this.#handlePageTransition(outlet);
    }
  }

  /**
   * React's `handleWaitingForIonPage` timeout: a view that rendered no IonPage (a bare nested outlet, a template of
   * plain elements) cannot be shown or hidden by a transition. Once the wait is over it becomes the active view,
   * the pages of the other views are hidden, and other page-less views are unmounted, since nothing else would
   * take them off the screen (React drops unmounted page-less views from `getChildrenToRender`).
   */
  #waitForIonPage(outlet: OutletRegistration, entering: ViewItem): void {
    if (outlet.ionPageWait) cancel(outlet.ionPageWait);
    outlet.ionPageWait = later(() => {
      outlet.ionPageWait = undefined;
      if (
        this.isDestroying ||
        entering.ionPageElement ||
        !entering.mount ||
        outlet.enteringViewId !== entering.id
      )
        return;
      this.#pageless.add(entering);
      for (const view of this.viewStacks.getViewStack(outlet.id) ?? []) {
        if (view === entering || !view.mount) continue;
        if (view.ionPageElement) hidePage(view.ionPageElement);
        else if (this.#pageless.has(view)) this.#unmountPageless(view);
      }
      outlet.activeViewId = entering.id;
    }, ION_PAGE_WAIT_TIMEOUT_MS);
  }

  #unmountPageless(view: ViewItem): void {
    this.#pageless.delete(view);
    view.reset();
  }

  /** React's `isPathnameInScope(pathname, outletMountPath)`, with the parent view's URL as the mount path. */
  #mountPathCovers(outlet: OutletRegistration): boolean {
    const parentKey = outlet.parentKey;
    if (!parentKey || parentKey === ROOT_PARENT) return false;
    let parent: ViewItem | undefined;
    for (const view of this.#views.values()) {
      if (
        parentKey.startsWith('name:')
          ? view.level.name === parentKey.slice(5)
          : view.key === parentKey
      ) {
        parent = view;
        break;
      }
    }
    if (!parent?.level.pathname) return false;
    const mountPath = splitUrl(
      this.#toAppUrl(parent.level.pathname),
    ).pathname.replace(/\/$/, '');
    const { pathname } = this.routeInfo;
    return (
      mountPath === '' ||
      pathname === mountPath ||
      pathname.startsWith(`${mountPath}/`)
    );
  }

  /**
   * React's `handleOutOfScopeOutlet`: the parent view left, so the pages of this outlet leave too. On the first
   * navigation out of scope, visible pages get will/did-leave (core dispatches them without bubbling, so the
   * parent's events never reach them) and every view is unmounted after `VIEW_UNMOUNT_DELAY_MS`; coming back
   * creates them again. An `@ionPage` outlet whose parent outlet can swipe back keeps its views, so the gesture
   * reveals a full page.
   *
   * React decides "out of scope" by URL (`isPathnameInScope`): while the URL is still under the parent view's own
   * URL, the outlet is left alone, views and all. That is the case of a container route at `/` (React's root
   * `/*`) whose sibling is pushed over it: back reveals the container with its pages as they were.
   */
  #leaveWithParent(outlet: OutletRegistration): void {
    if (outlet.outOfScope || this.#mountPathCovers(outlet)) return;
    outlet.outOfScope = true;

    const el = outlet.el as unknown as HTMLIonRouterOutletElement | undefined;
    if (el?.classList.contains('ion-page')) {
      const parentOutlet = el.parentElement?.closest('ion-router-outlet');
      if (parentOutlet?.swipeGesture === true) {
        // The kept views would keep their overlays open over the page the gesture is meant for.
        dismissPresentedOverlays();
        return;
      }
    }

    const views = [...(this.viewStacks.getViewStack(outlet.id) ?? [])];
    for (const view of views) {
      const page = view.ionPageElement;
      if (page && isViewVisible(page)) {
        outlet.leftWithParent = true;
        lifecycle(page, 'ionViewWillLeave');
        lifecycle(page, 'ionViewDidLeave');
      }
    }
    outlet.outOfScopeTimer = later(() => {
      outlet.outOfScopeTimer = undefined;
      if (this.isDestroying || !this.#outlets.has(outlet.id)) return;
      for (const view of views) view.reset();
      outlet.activeViewId = undefined;
      outlet.leftWithParent = false;
    }, VIEW_UNMOUNT_DELAY_MS);
  }

  // -------------------------------------------------------------------------------------------------------------
  // Pages
  // -------------------------------------------------------------------------------------------------------------

  /** `IonPage` calls this (through the nav context) once its element is in the DOM. */
  registerIonPage(page: HTMLElement): PageRegistration | null {
    const view = this.#viewForPage(page);
    if (!view) return null;
    this.viewStacks.registerIonPage(view, page);
    this.#pageless.delete(view);
    if (view.registerCallback) {
      const callback = view.registerCallback;
      schedule('afterRender', callback);
    }
    return {
      unregister: () => {
        if (view.ionPageElement === page) {
          view.ionPageElement = undefined;
          view.ionRoute = false;
        }
      },
    };
  }

  #viewForPage(page: HTMLElement): ViewItem | undefined {
    const id = markerFor(page);
    return id ? this.#views.get(id) : undefined;
  }

  #handlePageTransition(outlet: OutletRegistration): Promise<void> {
    return this.#enqueue(outlet, () => this.#pageTransition(outlet));
  }

  /** Runs `task` after the outlet's earlier transitions, under the test waiter. */
  async #enqueue(
    outlet: OutletRegistration,
    task: () => Promise<unknown>,
  ): Promise<void> {
    const token = waiter.beginAsync();
    try {
      const run = outlet.queue.then(task);
      outlet.queue = run.then(
        () => undefined,
        () => undefined,
      );
      await run;
      // transitionPages reveals a first page in the next frame.
      await new Promise((resolve) => requestAnimationFrame(resolve));
    } finally {
      waiter.endAsync(token);
    }
  }

  /** Port of Vue's `handlePageTransition`, with React's root navigation. */
  async #pageTransition(outlet: OutletRegistration): Promise<void> {
    const outletEl = outlet.el;
    if (!outletEl || outlet.parentKey === undefined) {
      outlet.pendingTransition = true;
      return;
    }
    const routeInfo = this.routeInfo;
    const entering = outlet.enteringViewId
      ? this.#views.get(outlet.enteringViewId)
      : undefined;
    if (!entering) return;
    let leaving = outlet.activeViewId
      ? this.#views.get(outlet.activeViewId)
      : undefined;
    if (leaving && (!leaving.mount || !leaving.ionPageElement))
      leaving = undefined;
    leaving ??= this.viewStacks.findLeavingViewItemByRouteInfo(
      routeInfo,
      outlet.id,
    );
    // A view that was never shown is not leaving, even when the last URL matched it: Ember 7.5 renders during a
    // redirect from an index route, so the first page registers after the replace that left its intermediate URL.
    if (leaving === entering && outlet.activeViewId !== entering.id)
      leaving = undefined;

    if (entering === leaving) {
      // A view that rendered a new IonPage while it stayed active (React transitions on every registration).
      const el = entering.ionPageElement;
      if (el && !isViewVisible(el)) {
        showPage(el);
        el.classList.remove('ion-page-invisible');
      }
      if (outlet.leftWithParent && entering.ionPageElement) {
        lifecycle(entering.ionPageElement, 'ionViewWillEnter');
        lifecycle(entering.ionPageElement, 'ionViewDidEnter');
      }
      outlet.leftWithParent = false;
      outlet.activeViewId = entering.id;
      return;
    }

    const enteringEl = entering.ionPageElement;
    if (!enteringEl) {
      // A page-less view replaced by another one (a chain of redirects that navigate on render) is gone.
      this.#replacedPagelessView(outlet, routeInfo, entering)?.reset();
      // Its IonPage has not registered yet; `registerCallback` runs this again.
      if (entering.mount && !entering.registerCallback) {
        console.warn(
          `[ionic-ember-router] The view for route "${entering.level.name}" does not have an IonPage as the root ` +
            'element of its template. Wrap the route template in <IonPage> so transitions work.',
        );
      }
      return;
    }

    outlet.leftWithParent = false;

    // The loading page of this navigation: the real page replaces it in place.
    if (leaving?.provisional) {
      const previous =
        this.#provisional?.view === leaving
          ? this.#provisional.previous
          : undefined;
      outlet.activeViewId = entering.id;
      await transitionPages(outletEl, enteringEl, leaving.ionPageElement, {
        direction: 'none',
        showGoBack: !!routeInfo.pushedByRoute,
      });
      this.#removeProvisional(leaving);
      if (previous && previous !== entering && previous.mount)
        this.viewStacks.cleanupAfterTransition(
          outlet.id,
          entering,
          previous,
          routeInfo,
          { preserveOnPop: isPreservableOnPop },
        );
      return;
    }

    // Pages swapped ahead of a navigation that ended elsewhere (a redirect): undo, then transition normally.
    const swiped = this.#swipe;
    if (this.#skipTransition && swiped && swiped.entering !== entering) {
      this.#skipTransition = false;
      this.#swipe = undefined;
      const wrongEl = swiped.entering.ionPageElement;
      if (wrongEl && swiped.entering !== leaving) hidePage(wrongEl);
      const backEl = swiped.leaving.ionPageElement;
      if (backEl) {
        backEl.style.removeProperty('display');
        showPage(backEl);
      }
    }

    let leavingEl = leaving?.ionPageElement;
    const isRoot = routeInfo.routeDirection === 'root';
    if (isRoot) {
      this.#unmountAllBut(outlet, entering);
      leaving = undefined;
      leavingEl = undefined;
    }

    if (
      !this.#skipTransition &&
      leavingEl &&
      isViewVisible(enteringEl) &&
      !isViewVisible(leavingEl)
    ) {
      outlet.activeViewId = entering.id;
      return;
    }

    outlet.activeViewId = entering.id;
    for (const view of this.viewStacks.getViewStack(outlet.id) ?? []) {
      if (view !== entering && view.mount && this.#pageless.has(view))
        this.#unmountPageless(view);
    }
    const skipCommit = this.#skipTransition;
    const previewed = this.#swipe?.preview !== undefined;
    this.#skipTransition = false;
    this.#swipe = undefined;
    if (!leavingEl) showPage(enteringEl);
    const instant = !skipCommit && !!leavingEl && isInsidePageContent(outletEl);
    if (instant && leavingEl) {
      leavingEl.style.setProperty('visibility', 'hidden');
      leavingEl.setAttribute('aria-hidden', 'true');
    }

    await transitionPages(outletEl, enteringEl, leavingEl, {
      direction: routeInfo.routeDirection,
      showGoBack: !!routeInfo.pushedByRoute,
      animationBuilder:
        routeInfo.routeAnimation ?? outlet.options.animation?.(),
      skipCommit,
      instant,
    });

    // A navigation that started while this one animated owns the outlet now: its views must not be unmounted by
    // this one's cleanup (browser forward right after back would unmount the page it re-enters).
    const superseded =
      outlet.enteringViewId !== entering.id || this.routeInfo !== routeInfo;
    if (leaving && leaving !== entering && !superseded) {
      const replaced = this.#replacedPagelessView(outlet, routeInfo, entering);
      if (replaced && replaced !== leaving) {
        // React's `cleanupPageBehindPagelessView`: the replace took out the page-less view, not the page that
        // was showing behind it. That page stays while back can still reach it.
        replaced.reset();
        if (!this.#viewIdsInHistory(outlet).has(leaving.id)) leaving.reset();
      } else {
        this.viewStacks.cleanupAfterTransition(
          outlet.id,
          entering,
          leaving,
          routeInfo,
          {
            preserveOnPop:
              skipCommit && !previewed ? undefined : isPreservableOnPop,
          },
        );
      }
      this.#cleanupOrphanedSiblingViews(outlet, routeInfo, entering, leaving);
    }
  }

  /** The page-less view (no IonPage, e.g. one that navigates on render) that a replace navigated away from. */
  #replacedPagelessView(
    outlet: OutletRegistration,
    routeInfo: RouteInfo,
    entering: ViewItem,
  ): ViewItem | undefined {
    if (routeInfo.routeAction !== 'replace') return undefined;
    const view = this.viewStacks.findViewItemByPathname(
      routeInfo.lastPathname ?? '',
      outlet.id,
    );
    return view && view !== entering && view.mount && !view.ionPageElement
      ? view
      : undefined;
  }

  /** React's `getViewIdsInHistory`: views of the outlet that a location history entry resolves to. */
  #viewIdsInHistory(outlet: OutletRegistration): Set<string> {
    const ids = new Set<string>();
    for (const pathname of this.state.locationHistory.getPathnames()) {
      const view = this.viewStacks.findViewItemByPathname(pathname, outlet.id);
      if (view) ids.add(view.id);
    }
    return ids;
  }

  /**
   * React's `cleanupOrphanedSiblingViews`: after a replace (or a `none` push into a container view), views of
   * sibling routes (same parent route, not at the top level) that no history entry leads to any more are hidden
   * and unmounted; only the leaving view would be otherwise. A container is a view with child routes (React's
   * `/*` routes), an index route has no path of its own (React skips views without a path).
   */
  #cleanupOrphanedSiblingViews(
    outlet: OutletRegistration,
    routeInfo: RouteInfo,
    entering: ViewItem,
    leaving: ViewItem | undefined,
  ): void {
    const name = entering.level.name;
    if (isIndexRoute(name)) return;
    const isContainer = (view: ViewItem) => !view.level.isLeaf;
    const isPushToContainer =
      routeInfo.routeAction === 'push' &&
      routeInfo.routeDirection === 'none' &&
      isContainer(entering);
    if (routeInfo.routeAction !== 'replace' && !isPushToContainer) return;
    const isSameContainerRoute =
      isContainer(entering) && leaving?.level.name === name;
    const isNavigatingWithinContainer =
      isPushToContainer &&
      !leaving &&
      !!entering.level.pathname &&
      !!routeInfo.prevRouteLastPathname?.startsWith(entering.level.pathname);
    if (
      entering === leaving ||
      isSameContainerRoute ||
      isNavigatingWithinContainer
    )
      return;

    const inHistory = this.#viewIdsInHistory(outlet);
    const parent = parentRouteName(name);
    if (!parent) return;
    for (const view of this.viewStacks.getViewStack(outlet.id) ?? []) {
      if (
        view === entering ||
        view === leaving ||
        !view.mount ||
        isIndexRoute(view.level.name) ||
        inHistory.has(view.id) ||
        isContainer(view)
      )
        continue;
      if (parentRouteName(view.level.name) === parent) {
        if (view.ionPageElement) hidePage(view.ionPageElement);
        view.reset();
      }
    }
  }

  /** React's `handleRootNavigation`: visible pages get will/did-leave, every other view is unmounted. */
  #unmountAllBut(outlet: OutletRegistration, entering: ViewItem): void {
    for (const view of this.viewStacks.getViewStack(outlet.id) ?? []) {
      if (view === entering) continue;
      const el = view.ionPageElement;
      if (el && isViewVisible(el)) {
        lifecycle(el, 'ionViewWillLeave');
        lifecycle(el, 'ionViewDidLeave');
      }
      view.reset();
    }
  }

  // -------------------------------------------------------------------------------------------------------------
  // Swipe back (DESIGN 9.7)
  // -------------------------------------------------------------------------------------------------------------

  #swipeTarget(
    outlet: OutletRegistration,
  ): { entering: ViewItem; leaving: ViewItem } | undefined {
    const stack = this.viewStacks.getViewStack(outlet.id);
    if (!stack || stack.length <= 1) return undefined;
    const pushedBy = this.routeInfo.pushedByRoute;
    if (!pushedBy) return undefined;
    const entering = this.viewStacks.findViewItemByPathname(
      pushedBy,
      outlet.id,
    );
    const leaving = outlet.activeViewId
      ? this.#views.get(outlet.activeViewId)
      : undefined;
    if (
      !entering?.mount ||
      !entering.ionPageElement ||
      !leaving?.ionPageElement ||
      entering === leaving
    ) {
      return undefined;
    }
    return { entering, leaving };
  }

  #canStartSwipe(outlet: OutletRegistration): boolean {
    return !this.#skipTransition && this.#swipeTarget(outlet) !== undefined;
  }

  #onSwipeStart(outlet: OutletRegistration): void {
    const target = this.#swipeTarget(outlet);
    if (!target || !outlet.el) return;
    this.#swipe = target;
    void transitionPages(
      outlet.el,
      target.entering.ionPageElement!,
      target.leaving.ionPageElement,
      {
        direction: 'back',
        showGoBack: canGoBack(this.state, 2),
        progressAnimation: true,
        animationBuilder:
          this.routeInfo.routeAnimation ?? outlet.options.animation?.(),
      },
    );
  }

  #onSwipeEnd(_outlet: OutletRegistration, shouldContinue: boolean): void {
    if (shouldContinue) {
      this.#skipTransition = true;
      this.#navigateBack();
      return;
    }
    const el = this.#swipe?.entering.ionPageElement;
    if (el) hidePage(el);
    this.#swipe = undefined;
  }

  /** A swipe completed in the DOM but Ember aborted the transition: show the page we left again. */
  #cancelSwipe(): void {
    if (!this.#skipTransition || !this.#swipe) return;
    this.#skipTransition = false;
    const { entering, leaving, outlet, preview } = this.#swipe;
    this.#swipe = undefined;
    if (outlet && preview) {
      // A previewed navigation that Ember aborted: animate back to the page we left.
      void this.#enqueue(outlet, async () => {
        const back = leaving.ionPageElement;
        const from = entering.ionPageElement;
        if (!back || !from) return;
        await transitionPages(outlet.el!, back, from, {
          direction: preview === 'back' ? 'forward' : 'back',
          showGoBack: true,
        });
      });
      return;
    }
    if (entering.ionPageElement) hidePage(entering.ionPageElement);
    if (leaving.ionPageElement) showPage(leaving.ionPageElement);
  }
}

/**
 * @ionic/react-router's `isViewItemPreservableOnPop`: a leaf route without dynamic segments. Routes with params
 * get one view per value (keeping them piles up hidden views); routes with children hold nested outlets that must
 * rebuild on re-entry.
 */
function isPreservableOnPop(view: ViewItem): boolean {
  const { level } = view;
  return !!level.isLeaf && Object.keys(level.paramValues).length === 0;
}

interface Provisional {
  outlet: OutletRegistration;
  view: ViewItem;
  /** The page the loading page covers. */
  previous: ViewItem;
  direction: 'back' | 'forward';
}

/** The route name of an outlet's `parentKey`. */
function routeNameOfKey(key: string | undefined): string | undefined {
  if (key === undefined) return undefined;
  if (key === ROOT_PARENT) return 'application';
  if (key.startsWith('name:')) return key.slice(5);
  return key.slice(0, key.indexOf('|'));
}

/**
 * React's `applySkipAnimationIfNeeded`: an outlet inside a page's `ion-content` (an `ion-content` between it and the
 * nearest `.ion-page`) shows its pages inside scrollable content, where an animation would overlap two pages with
 * two scrollbars. Its transitions are instant, and the leaving page is hidden with inline `visibility: hidden`
 * first (core's `beforeTransition` would undo `ion-page-hidden`). Outlets that are pages themselves (tabs,
 * `@ionPage`, a route's bare outlet) animate.
 */
function isInsidePageContent(outletEl: HTMLElement): boolean {
  for (let el = outletEl.parentElement; el; el = el.parentElement) {
    if (el.classList.contains('ion-page')) return false;
    if (el.tagName === 'ION-CONTENT') return true;
  }
  return false;
}

/** The leaving page of an instant transition is hidden before the commit (see `isInsidePageContent`). */
function hideIfInstant(
  outletEl: HTMLElement,
  leavingEl: HTMLElement | undefined,
): HTMLElement | undefined {
  if (leavingEl && isInsidePageContent(outletEl)) {
    leavingEl.style.setProperty('visibility', 'hidden');
    leavingEl.setAttribute('aria-hidden', 'true');
  }
  return leavingEl;
}

/**
 * React's `dismissPresentedOverlays`: every overlay core counts as presented (no `overlay-hidden` class) is
 * dismissed; one that is already dismissing or whose `canDismiss` refuses is left alone.
 */
function dismissPresentedOverlays(): void {
  if (typeof document === 'undefined') return;
  const overlays = document.querySelectorAll<HTMLIonModalElement>(
    'ion-modal, ion-popover, ion-action-sheet, ion-alert, ion-loading',
  );
  for (const overlay of Array.from(overlays)) {
    if (
      overlay.classList.contains('overlay-hidden') ||
      typeof overlay.dismiss !== 'function'
    )
      continue;
    overlay.dismiss().catch(() => undefined);
  }
}

function isIndexRoute(name: string): boolean {
  return name === 'index' || name.endsWith('.index');
}

/** The parent of a route name; `undefined` for a top-level route (React leaves those alone). */
function parentRouteName(name: string): string | undefined {
  const dot = name.lastIndexOf('.');
  return dot > 0 ? name.slice(0, dot) : undefined;
}

/** Whether a rendered `ion-tab-bar` has buttons for both tabs. */
function sameTabBar(tab: string, other: string | undefined): boolean {
  if (other === undefined || typeof document === 'undefined') return false;
  for (const bar of Array.from(document.querySelectorAll('ion-tab-bar'))) {
    const tabs = Array.from(bar.querySelectorAll('ion-tab-button')).map(
      (b) => b.tab,
    );
    if (tabs.includes(tab) && tabs.includes(other)) return true;
  }
  return false;
}

/** The id of the `data-ion-view` marker rendered right before a page in an outlet. */
/** The marker of the view whose root elements include `node`, when `node` is a direct child of an outlet. */
function viewMarkerBefore(node: Element): string | undefined {
  if (node.parentElement?.tagName !== 'ION-ROUTER-OUTLET') return undefined;
  for (
    let el = node.previousElementSibling;
    el;
    el = el.previousElementSibling
  ) {
    const id = el.getAttribute(MARKER_ATTR);
    if (id !== null) return id;
  }
  return undefined;
}

function markerFor(page: HTMLElement): string | undefined {
  if (page.parentElement?.tagName !== 'ION-ROUTER-OUTLET') return undefined;
  for (
    let el = page.previousElementSibling;
    el;
    el = el.previousElementSibling
  ) {
    const id = el.getAttribute(MARKER_ATTR);
    if (id !== null) return id;
    if (el.classList.contains('ion-page')) return undefined;
  }
  return undefined;
}

declare module '@ember/service' {
  interface Registry {
    'ion-router': IonRouterService;
  }
}
