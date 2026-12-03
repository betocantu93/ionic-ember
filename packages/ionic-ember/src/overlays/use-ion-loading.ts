import type { LoadingOptions, SpinnerTypes } from '@ionic/core/components';
import { loadingController } from './controllers.ts';
import { useController } from './use-overlay.ts';
import type { HookOverlayOptions } from './types.ts';

export interface UseIonLoadingResult {
  /**
   * Presents the loading indicator.
   * @param message Optional - Text content to display in the loading indicator, defaults to blank string
   * @param duration Optional - Number of milliseconds to wait before dismissing the loading indicator
   * @param spinner Optional - The name of the spinner to display, defaults to "lines"
   */
  present(
    message?: string,
    duration?: number,
    spinner?: SpinnerTypes,
  ): Promise<void>;
  /** Presents the loading indicator with the options of `IonLoading`. */
  present(options: LoadingOptions & HookOverlayOptions): Promise<void>;
  /** Dismisses the loading indicator. */
  dismiss(): Promise<void>;
}

/** @ionic/react `useIonLoading`; `context` is a destroyable: destroying it dismisses an open loading indicator. */
export function useIonLoading(context: object): UseIonLoadingResult {
  const handle = useController<LoadingOptions, HTMLIonLoadingElement>(
    context,
    'ionLoading',
    loadingController,
  );
  return {
    present: (
      messageOrOptions: string | (LoadingOptions & HookOverlayOptions) = {},
      duration?: number,
      spinner?: SpinnerTypes,
    ) =>
      typeof messageOrOptions === 'string'
        ? handle.present({ message: messageOrOptions, duration, spinner })
        : handle.present(messageOrOptions),
    dismiss: () => handle.dismiss(),
  };
}
