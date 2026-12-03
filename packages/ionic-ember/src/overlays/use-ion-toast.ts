import type { ToastOptions } from '@ionic/core/components';
import { toastController } from './controllers.ts';
import { useController } from './use-overlay.ts';
import type { HookOverlayOptions } from './types.ts';

export interface UseIonToastResult {
  /**
   * Presents the toast.
   * @param message Message to be shown in the toast.
   * @param duration Optional - How many milliseconds to wait before hiding the toast. By default, it will show
   *   until `dismiss()` is called.
   */
  present(message: string, duration?: number): Promise<void>;
  /** Presents the toast with the options of `IonToast`. */
  present(options: ToastOptions & HookOverlayOptions): Promise<void>;
  /** Dismisses the toast. */
  dismiss(): Promise<void>;
}

/** @ionic/react `useIonToast`; `context` is a destroyable: destroying it dismisses an open toast. */
export function useIonToast(context: object): UseIonToastResult {
  const handle = useController<ToastOptions, HTMLIonToastElement>(
    context,
    'ionToast',
    toastController,
  );
  return {
    present: (
      messageOrOptions: string | (ToastOptions & HookOverlayOptions),
      duration?: number,
    ) =>
      typeof messageOrOptions === 'string'
        ? handle.present({ message: messageOrOptions, duration })
        : handle.present(messageOrOptions),
    dismiss: () => handle.dismiss(),
  };
}
