import type { Components, OverlayEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-action-sheet.js';
import ionBind from '../../modifiers/ion-bind.ts';
import InlineOverlay from './inline-overlay.ts';
import type { InlineOverlayArgs, OverlayProps } from './inline-overlay.ts';

defineCustomElement();

export interface IonActionSheetSignature {
  Element: HTMLIonActionSheetElement;
  Args: OverlayProps<Components.IonActionSheet> &
    InlineOverlayArgs & {
      onIonActionSheetDidPresent?: (
        event: CustomEvent<void> & { target: HTMLIonActionSheetElement },
      ) => void;
      onIonActionSheetWillPresent?: (
        event: CustomEvent<void> & { target: HTMLIonActionSheetElement },
      ) => void;
      onIonActionSheetWillDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonActionSheetElement;
        },
      ) => void;
      onIonActionSheetDidDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonActionSheetElement;
        },
      ) => void;
    };
  Blocks: { default: [] };
}

/**
 * Inline `<ion-action-sheet>` (@ionic/react `IonActionSheet`). Configured through args (`@header`, `@buttons`, ...); a block is optional.
 *
 * Open it with `@isOpen` or `@trigger`; `@onDidDismiss` (and `@onWillPresent`, `@onDidPresent`, `@onWillDismiss`,
 * or the long forms `@onIonActionSheetDidDismiss`, ...) report the lifecycle. Every other arg is set as a property.
 */
export default class IonActionSheet extends InlineOverlay<IonActionSheetSignature> {
  <template>
    <div class="ion-ember-overlay-anchor" hidden><ion-action-sheet
        {{this.setup}}
        {{ionBind this.args skip=this.skipped}}
        ...attributes
      >{{#if (has-block)}}{{#if this.renderContents}}<div
              class="ion-delegate-host"
              {{this.registerWrapper}}
            >{{yield}}</div>{{/if}}{{/if}}</ion-action-sheet></div>
  </template>
}
