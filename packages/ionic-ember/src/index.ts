// Setup and platform
export {
  setupIonicEmber,
  getConfig,
  isPlatform,
  getPlatforms,
} from './setup.ts';
export * from './core-reexports.ts';
export type { NativeArgs } from './types.ts';
export { createDebugLogger } from './utils/debug.ts';
export { generateId } from './utils/generate-id.ts';
export type { DebugLogger } from './utils/debug.ts';

// Element binding
export { default as ionBind } from './modifiers/ion-bind.ts';

// Components
export * from './components/generated/index.ts';
export { default as IonApp } from './components/ion-app.gts';
export { default as IonPage } from './components/ion-page.gts';
export { default as IonIcon } from './components/ion-icon.gts';
export { default as IonButton } from './components/routing/ion-button.gts';
export { default as IonCard } from './components/routing/ion-card.gts';
export { default as IonFabButton } from './components/routing/ion-fab-button.gts';
export { default as IonItem } from './components/routing/ion-item.gts';
export { default as IonItemOption } from './components/routing/ion-item-option.gts';
export { default as IonRouterLink } from './components/routing/ion-router-link.gts';
export { default as IonBreadcrumb } from './components/routing/ion-breadcrumb.gts';

// Lifecycle
export {
  onIonViewWillEnter,
  onIonViewDidEnter,
  onIonViewWillLeave,
  onIonViewDidLeave,
} from './lifecycle/modifiers.ts';

// Navigation contract (implemented by ionic-ember-router)
export {
  getNavContext,
  setNavContext,
  useIonRouter,
  defaultNavContext,
} from './nav/nav-context.ts';
export type { NavContextState, PageRegistration } from './nav/nav-context.ts';
export type {
  RouteInfo,
  RouteTarget,
  RouterDirection,
  RouteAction,
  RouterOptions,
  HrefArgs,
  IonRouterApi,
} from './nav/types.ts';

// Navigation without the Ember router: IonNav, tabs, back button, plain outlet, hooks
export * from './nav-components/index.ts';

// Overlays: EmberDelegate, controllers, use* functions, inline overlay components
export * from './overlays/index.ts';
