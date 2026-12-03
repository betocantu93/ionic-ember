import type { Components, OverlayEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-popover.js';
import ionBind from '../../modifiers/ion-bind.ts';
import InlineOverlay from './inline-overlay.ts';
import type { InlineOverlayArgs, OverlayProps } from './inline-overlay.ts';

defineCustomElement();

export interface IonPopoverSignature {
  Element: HTMLIonPopoverElement;
  Args: OverlayProps<Components.IonPopover> &
    InlineOverlayArgs & {
      onIonPopoverDidPresent?: (
        event: CustomEvent<void> & { target: HTMLIonPopoverElement },
      ) => void;
      onIonPopoverWillPresent?: (
        event: CustomEvent<void> & { target: HTMLIonPopoverElement },
      ) => void;
      onIonPopoverWillDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonPopoverElement;
        },
      ) => void;
      onIonPopoverDidDismiss?: (
        event: CustomEvent<OverlayEventDetail> & {
          target: HTMLIonPopoverElement;
        },
      ) => void;
    };
  Blocks: { default: [] };
}

/**
 * Inline `<ion-popover>` (@ionic/react `IonPopover`). Block contents are the popover's view (wrapped in `div.ion-delegate-host`).
 *
 * Open it with `@isOpen` or `@trigger`; `@onDidDismiss` (and `@onWillPresent`, `@onDidPresent`, `@onWillDismiss`,
 * or the long forms `@onIonPopoverDidDismiss`, ...) report the lifecycle. Every other arg is set as a property.
 */
export default class IonPopover extends InlineOverlay<IonPopoverSignature> {
  <template>
    <div class="ion-ember-overlay-anchor" hidden><ion-popover
        {{this.setup}}
        {{ionBind this.args skip=this.skipped}}
        ...attributes
      >{{#if this.renderContents}}<div
            class="ion-delegate-host"
            {{this.registerWrapper}}
          >{{yield}}</div>{{/if}}</ion-popover></div>
  </template>
}
