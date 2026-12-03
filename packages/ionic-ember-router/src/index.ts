// Public API (DESIGN 9.3)
export { default as IonRouterOutlet } from './components/ion-router-outlet.gts';
export type { IonRouterOutletSignature } from './components/ion-router-outlet.gts';
export { default as IonRouterService } from './services/ion-router.ts';
export type {
  IonRouterSetupOptions,
  OutletOptions,
} from './services/ion-router.ts';
export { setupIonicRouter } from './setup.ts';
export { LookupRouteSource } from './sources/lookup.ts';
export type { RouteSource, EmberRouteInfoLike } from './sources/source.ts';
export { useIonRouter } from 'ionic-ember';
export type {
  IonRouterApi,
  RouteInfo,
  RouteTarget,
  RouterOptions,
} from 'ionic-ember';

// ---------------------------------------------------------------------------------------------------------------
// INTERNAL (router core, M8). Exported for the service/outlet work and tests; not public API yet, may change or
// move before the first release. The coordinator decides what stays exported.
// ---------------------------------------------------------------------------------------------------------------
export { LocationHistory } from './core/location-history.ts';
export { ViewStacks, type ResolveKeys } from './core/view-stacks.ts';
export {
  ViewItem,
  viewKey,
  stableStringify,
  type ViewItemInit,
} from './core/view-item.ts';
export {
  handleHistoryChange,
  createHistoryState,
  getLeavingRouteInfo,
  canGoBack,
  planNavigateBack,
  planResetTab,
  planChangeTab,
  setCurrentTab,
  type HistoryState,
  type HistoryChangeInput,
  type HistoryChangeResult,
  type NavigationPlan,
} from './core/history-change.ts';
export {
  transitionPages,
  commitOptions,
  isViewVisible,
  hidePage,
  showPage,
  lifecycle,
  COMMIT_TIMEOUT_MS,
  type RouterOutletLike,
  type OutletCommitOptions,
  type TransitionPagesOptions,
  type TransitionOutcome,
} from './core/transition.ts';
export {
  splitUrl,
  type RouteDirection,
  type RouteParams,
  type NavigationInformation,
  type LocationLike,
  type ResolvedLevel,
} from './core/route-info.ts';
export type {
  HistoryAdapter,
  HistoryNavigation,
  ReadHint,
} from './history/adapter.ts';
export { BrowserHistoryAdapter, POSITION_KEY } from './history/browser.ts';
export { MemoryHistoryAdapter, type MemoryNavigate } from './history/memory.ts';
