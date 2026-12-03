import type { Components, OverlayEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-loading.js';
import ionBind from '../../modifiers/ion-bind.ts';
import InlineOverlay from './inline-overlay.ts';
import type { InlineOverlayArgs, OverlayProps } from './inline-overlay.ts';

defineCustomElement();

export interface IonLoadingSignature {
  Element: HTMLIonLoadingElement;
  Args: OverlayProps<Components.IonLoading> &
    InlineOverlayArgs & {
      onIonLoadingDidPresent?: (
        event: CustomEvent<void> & { target: HTMLIonLoadingElement },
      ) => void;
      onIonLoadingWillPresent?: (
        event: CustomEvent<void> & { target: HTMLIonLoadingElement },
      ) => void;
      onIonLoadingWillDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonLoadingElement;
        },
      ) => void;
      onIonLoadingDidDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonLoadingElement;
        },
      ) => void;
    };
  Blocks: { default: [] };
}

/**
 * Inline `<ion-loading>` (@ionic/react `IonLoading`). Configured through args (`@message`, `@duration`, `@spinner`, ...); a block is optional.
 *
 * Open it with `@isOpen` or `@trigger`; `@onDidDismiss` (and `@onWillPresent`, `@onDidPresent`, `@onWillDismiss`,
 * or the long forms `@onIonLoadingDidDismiss`, ...) report the lifecycle. Every other arg is set as a property.
 */
export default class IonLoading extends InlineOverlay<IonLoadingSignature> {
  <template>
    <div class="ion-ember-overlay-anchor" hidden><ion-loading
        {{this.setup}}
        {{ionBind this.args skip=this.skipped}}
        ...attributes
      >{{#if (has-block)}}{{#if this.renderContents}}<div
              class="ion-delegate-host"
              {{this.registerWrapper}}
            >{{yield}}</div>{{/if}}{{/if}}</ion-loading></div>
  </template>
}
