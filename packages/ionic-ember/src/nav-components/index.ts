// M6 public API (navigation without the Ember router). Re-exported from src/index.ts by the coordinator.
export { default as IonNav } from '../components/ion-nav.gts';
export type { IonNavSignature, NavPage } from '../components/ion-nav.gts';
export { default as IonBackButton } from '../components/ion-back-button.gts';
export type { IonBackButtonSignature } from '../components/ion-back-button.gts';
export { default as IonTabs } from '../components/ion-tabs.gts';
export type {
  IonTabsSignature,
  IonTabsContextState,
} from '../components/ion-tabs.gts';
export { default as IonTabBar } from '../components/ion-tab-bar.gts';
export type { IonTabBarSignature } from '../components/ion-tab-bar.gts';
export { default as IonTabButton } from '../components/ion-tab-button.gts';
export type { IonTabButtonSignature } from '../components/ion-tab-button.gts';
export { default as IonRouterOutlet } from '../components/ion-router-outlet.gts';
export type { IonRouterOutletSignature } from '../components/ion-router-outlet.gts';

export { useBackButton } from '../hooks/use-back-button.ts';
export type {
  BackButtonHandler,
  UseBackButtonResult,
} from '../hooks/use-back-button.ts';
export { useKeyboard } from '../hooks/use-keyboard.ts';
export type { UseKeyboardResult } from '../hooks/use-keyboard.ts';

export { default as ionAnimation } from '../modifiers/ion-animation.ts';
export type { IonAnimationOptions } from '../modifiers/ion-animation.ts';
