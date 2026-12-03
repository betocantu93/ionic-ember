import type { AlertButton, AlertOptions } from '@ionic/core/components';
import { alertController } from './controllers.ts';
import { useController } from './use-overlay.ts';
import type { HookOverlayOptions } from './types.ts';

export interface UseIonAlertResult {
  /**
   * Presents the alert.
   * @param message The main message to be displayed in the alert
   * @param buttons Optional - Array of buttons to be added to the alert
   */
  present(message: string, buttons?: AlertButton[]): Promise<void>;
  /** Presents the alert with the options of `IonAlert`. */
  present(options: AlertOptions & HookOverlayOptions): Promise<void>;
  /** Dismisses the alert. */
  dismiss(): Promise<void>;
}

/** @ionic/react `useIonAlert`; `context` is a destroyable: destroying it dismisses an open alert. */
export function useIonAlert(context: object): UseIonAlertResult {
  const handle = useController<AlertOptions, HTMLIonAlertElement>(
    context,
    'ionAlert',
    alertController,
  );
  return {
    present: (
      messageOrOptions: string | (AlertOptions & HookOverlayOptions),
      buttons?: AlertButton[],
    ) =>
      typeof messageOrOptions === 'string'
        ? handle.present({
            message: messageOrOptions,
            buttons: buttons ?? [{ text: 'Ok' }],
          })
        : handle.present(messageOrOptions),
    dismiss: () => handle.dismiss(),
  };
}
