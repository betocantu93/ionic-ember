import type { Components, OverlayEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-alert.js';
import ionBind from '../../modifiers/ion-bind.ts';
import InlineOverlay from './inline-overlay.ts';
import type { InlineOverlayArgs, OverlayProps } from './inline-overlay.ts';

defineCustomElement();

export interface IonAlertSignature {
  Element: HTMLIonAlertElement;
  Args: OverlayProps<Components.IonAlert> &
    InlineOverlayArgs & {
      onIonAlertDidPresent?: (
        event: CustomEvent<void> & { target: HTMLIonAlertElement },
      ) => void;
      onIonAlertWillPresent?: (
        event: CustomEvent<void> & { target: HTMLIonAlertElement },
      ) => void;
      onIonAlertWillDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonAlertElement;
        },
      ) => void;
      onIonAlertDidDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonAlertElement;
        },
      ) => void;
    };
  Blocks: { default: [] };
}

/**
 * Inline `<ion-alert>` (@ionic/react `IonAlert`). Configured through args (`@header`, `@buttons`, `@inputs`, ...); a block is optional.
 *
 * Open it with `@isOpen` or `@trigger`; `@onDidDismiss` (and `@onWillPresent`, `@onDidPresent`, `@onWillDismiss`,
 * or the long forms `@onIonAlertDidDismiss`, ...) report the lifecycle. Every other arg is set as a property.
 */
export default class IonAlert extends InlineOverlay<IonAlertSignature> {
  <template>
    <div class="ion-ember-overlay-anchor" hidden><ion-alert
        {{this.setup}}
        {{ionBind this.args skip=this.skipped}}
        ...attributes
      >{{#if (has-block)}}{{#if this.renderContents}}<div
              class="ion-delegate-host"
              {{this.registerWrapper}}
            >{{yield}}</div>{{/if}}{{/if}}</ion-alert></div>
  </template>
}
