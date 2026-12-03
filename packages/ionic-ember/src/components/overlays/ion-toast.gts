import type { Components, OverlayEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-toast.js';
import ionBind from '../../modifiers/ion-bind.ts';
import InlineOverlay from './inline-overlay.ts';
import type { InlineOverlayArgs, OverlayProps } from './inline-overlay.ts';

defineCustomElement();

export interface IonToastSignature {
  Element: HTMLIonToastElement;
  Args: OverlayProps<Components.IonToast> &
    InlineOverlayArgs & {
      onIonToastDidPresent?: (
        event: CustomEvent<void> & { target: HTMLIonToastElement },
      ) => void;
      onIonToastWillPresent?: (
        event: CustomEvent<void> & { target: HTMLIonToastElement },
      ) => void;
      onIonToastWillDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonToastElement;
        },
      ) => void;
      onIonToastDidDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonToastElement;
        },
      ) => void;
    };
  Blocks: { default: [] };
}

/**
 * Inline `<ion-toast>` (@ionic/react `IonToast`). Configured through args (`@message`, `@duration`, `@buttons`, ...); a block is optional.
 *
 * Open it with `@isOpen` or `@trigger`; `@onDidDismiss` (and `@onWillPresent`, `@onDidPresent`, `@onWillDismiss`,
 * or the long forms `@onIonToastDidDismiss`, ...) report the lifecycle. Every other arg is set as a property.
 */
export default class IonToast extends InlineOverlay<IonToastSignature> {
  <template>
    <div class="ion-ember-overlay-anchor" hidden><ion-toast
        {{this.setup}}
        {{ionBind this.args skip=this.skipped}}
        ...attributes
      >{{#if (has-block)}}{{#if this.renderContents}}<div
              class="ion-delegate-host"
              {{this.registerWrapper}}
            >{{yield}}</div>{{/if}}{{/if}}</ion-toast></div>
  </template>
}
