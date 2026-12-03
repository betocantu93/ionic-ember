import type { Components, OverlayEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-modal.js';
import ionBind from '../../modifiers/ion-bind.ts';
import InlineOverlay from './inline-overlay.ts';
import type { InlineOverlayArgs, OverlayProps } from './inline-overlay.ts';

defineCustomElement();

export interface IonModalSignature {
  Element: HTMLIonModalElement;
  Args: OverlayProps<Components.IonModal> &
    InlineOverlayArgs & {
      onIonModalDidPresent?: (
        event: CustomEvent<void> & { target: HTMLIonModalElement },
      ) => void;
      onIonModalWillPresent?: (
        event: CustomEvent<void> & { target: HTMLIonModalElement },
      ) => void;
      onIonModalWillDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonModalElement;
        },
      ) => void;
      onIonModalDidDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonModalElement;
        },
      ) => void;
    };
  Blocks: { default: [] };
}

/**
 * Inline `<ion-modal>` (@ionic/react `IonModal`). Block contents are the modal's view (wrapped in `div.ion-delegate-host.ion-page`).
 *
 * Open it with `@isOpen` or `@trigger`; `@onDidDismiss` (and `@onWillPresent`, `@onDidPresent`, `@onWillDismiss`,
 * or the long forms `@onIonModalDidDismiss`, ...) report the lifecycle. Every other arg is set as a property.
 */
export default class IonModal extends InlineOverlay<IonModalSignature> {
  <template>
    <div class="ion-ember-overlay-anchor" hidden><ion-modal
        {{this.setup}}
        {{ionBind this.args skip=this.skipped}}
        ...attributes
      >{{#if this.renderContents}}<div
            class="ion-delegate-host ion-page"
            {{this.registerWrapper}}
          >{{yield}}</div>{{/if}}</ion-modal></div>
  </template>
}
