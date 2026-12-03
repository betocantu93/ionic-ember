import {
  actionSheetController as coreActionSheetController,
  alertController as coreAlertController,
  loadingController as coreLoadingController,
  modalController as coreModalController,
  popoverController as corePopoverController,
  toastController as coreToastController,
} from '@ionic/core/components';
import type {
  ActionSheetOptions,
  AlertOptions,
  ComponentRef,
  FrameworkDelegate,
  LoadingOptions,
  ModalOptions,
  PopoverOptions,
  ToastOptions,
} from '@ionic/core/components';
import { defineCustomElement as defineActionSheet } from '@ionic/core/components/ion-action-sheet.js';
import { defineCustomElement as defineAlert } from '@ionic/core/components/ion-alert.js';
import { defineCustomElement as defineLoading } from '@ionic/core/components/ion-loading.js';
import { defineCustomElement as defineModal } from '@ionic/core/components/ion-modal.js';
import { defineCustomElement as definePopover } from '@ionic/core/components/ion-popover.js';
import { defineCustomElement as defineToast } from '@ionic/core/components/ion-toast.js';
import { EmberDelegate } from './delegate.ts';
import type { OverlayComponent } from './types.ts';

export { menuController } from '@ionic/core/components';

/**
 * Options of `modalController.create` / `popoverController.create`: `component` may be a Glimmer component, and
 * `componentProps` its args (a plain object, getters stay reactive, or a thunk). `delegate` defaults to
 * `EmberDelegate()` (page-wide owner); pass `EmberDelegate(getOwner(this))` to give the contents your app's services.
 */
export type WithEmberComponent<O> = Omit<O, 'component' | 'componentProps'> & {
  component: ComponentRef | OverlayComponent;
  componentProps?: object | (() => object);
  delegate?: FrameworkDelegate;
};

export type EmberModalOptions = WithEmberComponent<ModalOptions>;
export type EmberPopoverOptions = WithEmberComponent<PopoverOptions>;

interface CoreController<Opts, El> {
  create(options: Opts): Promise<El>;
  dismiss(data?: unknown, role?: string, id?: string): Promise<boolean>;
  getTop(): Promise<El | undefined>;
}

/**
 * Same as `createController` in @ionic/vue's `controllers.ts`: defines the element on `create` and, for modal and
 * popover, adds the framework delegate. Unlike Vue, core's controller objects are not mutated.
 */
function wrapController<Opts, El, CoreOpts>(
  defineCustomElement: () => void,
  core: CoreController<CoreOpts, El>,
  useDelegate: boolean,
): CoreController<Opts, El> {
  return {
    create(options: Opts): Promise<El> {
      defineCustomElement();
      if (!useDelegate) return core.create(options as unknown as CoreOpts);
      const withDelegate = options as Opts & { delegate?: FrameworkDelegate };
      return core.create({
        ...withDelegate,
        delegate: withDelegate.delegate ?? EmberDelegate(),
      } as unknown as CoreOpts);
    },
    dismiss: (data?: unknown, role?: string, id?: string) =>
      core.dismiss(data, role, id),
    getTop: () => core.getTop(),
  };
}

export const modalController = /*@__PURE__*/ wrapController<
  EmberModalOptions,
  HTMLIonModalElement,
  ModalOptions
>(defineModal, coreModalController, true);
export const popoverController = /*@__PURE__*/ wrapController<
  EmberPopoverOptions,
  HTMLIonPopoverElement,
  PopoverOptions
>(definePopover, corePopoverController, true);
export const alertController = /*@__PURE__*/ wrapController<
  AlertOptions,
  HTMLIonAlertElement,
  AlertOptions
>(defineAlert, coreAlertController, false);
export const actionSheetController = /*@__PURE__*/ wrapController<
  ActionSheetOptions,
  HTMLIonActionSheetElement,
  ActionSheetOptions
>(defineActionSheet, coreActionSheetController, false);
export const loadingController = /*@__PURE__*/ wrapController<
  LoadingOptions,
  HTMLIonLoadingElement,
  LoadingOptions
>(defineLoading, coreLoadingController, false);
export const toastController = /*@__PURE__*/ wrapController<
  ToastOptions,
  HTMLIonToastElement,
  ToastOptions
>(defineToast, coreToastController, false);
