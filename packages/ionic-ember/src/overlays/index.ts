// Public overlay API (DESIGN §3.1, §6). Re-exported from the package root by `src/index.ts`.

// Inline overlay components
export { default as IonModal } from '../components/overlays/ion-modal.gts';
export { default as IonPopover } from '../components/overlays/ion-popover.gts';
export { default as IonAlert } from '../components/overlays/ion-alert.gts';
export { default as IonActionSheet } from '../components/overlays/ion-action-sheet.gts';
export { default as IonLoading } from '../components/overlays/ion-loading.gts';
export { default as IonToast } from '../components/overlays/ion-toast.gts';
export { overlayAnchor } from '../components/overlays/inline-overlay.ts';
export type { IonModalSignature } from '../components/overlays/ion-modal.gts';
export type { IonPopoverSignature } from '../components/overlays/ion-popover.gts';
export type { IonAlertSignature } from '../components/overlays/ion-alert.gts';
export type { IonActionSheetSignature } from '../components/overlays/ion-action-sheet.gts';
export type { IonLoadingSignature } from '../components/overlays/ion-loading.gts';
export type { IonToastSignature } from '../components/overlays/ion-toast.gts';

// use* functions
export { useIonModal } from './use-ion-modal.ts';
export type { UseIonModalResult } from './use-ion-modal.ts';
export { useIonPopover } from './use-ion-popover.ts';
export type { UseIonPopoverResult } from './use-ion-popover.ts';
export { useIonAlert } from './use-ion-alert.ts';
export type { UseIonAlertResult } from './use-ion-alert.ts';
export { useIonToast } from './use-ion-toast.ts';
export type { UseIonToastResult } from './use-ion-toast.ts';
export { useIonActionSheet } from './use-ion-action-sheet.ts';
export type { UseIonActionSheetResult } from './use-ion-action-sheet.ts';
export { useIonLoading } from './use-ion-loading.ts';
export type { UseIonLoadingResult } from './use-ion-loading.ts';
export type { HookOverlayOptions, ArgsOf, ArgsOrThunk } from './types.ts';

// Controllers (Vue-style wrappers) and the framework delegate
export {
  modalController,
  popoverController,
  alertController,
  actionSheetController,
  loadingController,
  toastController,
  menuController,
} from './controllers.ts';
export type { EmberModalOptions, EmberPopoverOptions } from './controllers.ts';
export { EmberDelegate } from './delegate.ts';
