/**
 * Every feature of the `@ionic/react-router` test app (`react-router/test/base/src/App.tsx`), for the smoke test.
 * Root splat sibling is an app of its own (`root-splat-sibling.gts`).
 */
import type { Feature } from './index.gts';
import {
  contentChangeNavigation,
  dynamicIonpageClassnames,
  indexRouteReuse,
  redirectParams,
  searchParams,
  staleViewCleanup,
  tabHistoryIsolation,
  tabSearchParams,
} from './misc.gts';
import { nestedOutlet, nestedOutlet2 } from './nested-outlet.gts';
import { nestedParams } from './nested-params.gts';
import { modalAriaHidden, overlays } from './overlays.gts';
import {
  disabledButton,
  emptyPathSibling,
  indexSibling,
  navigateRoot,
  outletUnmountBeforeReady,
  routerLinkModifierClick,
  splatSibling,
  staleRegisterCatchAll,
  staleRegisterNoCatchAll,
  tabLifecycle,
} from './playwright.gts';
import { paramSwipeBack, replaceParams, replaceSibling } from './replace.gts';
import {
  dynamicRoutes,
  indexParamPriority,
  relativePaths,
  tabContext,
} from './cy.gts';
import { nestedTabsRelativeLinks, rootSplatTabs } from './relative-links.gts';
import { routing } from './routing.gts';
import {
  directionNoneBack,
  multipleTabs,
  multiStepBack,
  replaceAction,
} from './small.gts';
import { tabs } from './tabs.gts';

export const ALL_FEATURES: Feature[] = [
  routing,
  multipleTabs,
  nestedOutlet,
  nestedOutlet2,
  replaceAction,
  tabs,
  tabHistoryIsolation,
  overlays,
  nestedParams,
  contentChangeNavigation,
  searchParams,
  staleViewCleanup,
  indexRouteReuse,
  modalAriaHidden,
  redirectParams,
  multiStepBack,
  directionNoneBack,
  tabSearchParams,
  dynamicIonpageClassnames,
  tabLifecycle,
  routerLinkModifierClick,
  navigateRoot,
  outletUnmountBeforeReady,
  disabledButton,
  splatSibling,
  staleRegisterCatchAll,
  staleRegisterNoCatchAll,
  indexSibling,
  emptyPathSibling,
  paramSwipeBack,
  replaceParams,
  replaceSibling,
  dynamicRoutes,
  indexParamPriority,
  relativePaths,
  tabContext,
  nestedTabsRelativeLinks,
  rootSplatTabs,
];
