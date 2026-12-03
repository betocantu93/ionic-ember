import type {
  ActionSheetButton,
  ActionSheetOptions,
} from '@ionic/core/components';
import { actionSheetController } from './controllers.ts';
import { useController } from './use-overlay.ts';
import type { HookOverlayOptions } from './types.ts';

export interface UseIonActionSheetResult {
  /**
   * Presents the action sheet.
   * @param buttons An array of buttons for the action sheet
   * @param header Optional - Title for the action sheet
   */
  present(buttons: ActionSheetButton[], header?: string): Promise<void>;
  /** Presents the action sheet with the options of `IonActionSheet`. */
  present(options: ActionSheetOptions & HookOverlayOptions): Promise<void>;
  /** Dismisses the action sheet. */
  dismiss(): Promise<void>;
}

/** @ionic/react `useIonActionSheet`; `context` is a destroyable: destroying it dismisses an open action sheet. */
export function useIonActionSheet(context: object): UseIonActionSheetResult {
  const handle = useController<ActionSheetOptions, HTMLIonActionSheetElement>(
    context,
    'ionActionSheet',
    actionSheetController,
  );
  return {
    present: (
      buttonsOrOptions:
        ActionSheetButton[] | (ActionSheetOptions & HookOverlayOptions),
      header?: string,
    ) =>
      Array.isArray(buttonsOrOptions)
        ? handle.present({ buttons: buttonsOrOptions, header })
        : handle.present(buttonsOrOptions),
    dismiss: () => handle.dismiss(),
  };
}
