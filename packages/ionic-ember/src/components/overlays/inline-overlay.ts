import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import type { OverlayEventDetail } from '@ionic/core/components';
import type { NativeArgs } from '../../types.ts';

export type OverlayEventHandler = (
  event: CustomEvent<OverlayEventDetail>,
) => void;

/**
 * Core props of an overlay as args. Its methods are left out, in particular `onDidDismiss()` / `onWillDismiss()`,
 * whose names are taken by the event args.
 */
export type OverlayProps<T> = Omit<
  Partial<T>,
  | 'onDidDismiss'
  | 'onWillDismiss'
  | 'present'
  | 'dismiss'
  | 'getCurrentBreakpoint'
  | 'setCurrentBreakpoint'
>;

/** Args every inline overlay accepts on top of its core props. */
export interface InlineOverlayArgs extends NativeArgs {
  onDidDismiss?: OverlayEventHandler;
  onDidPresent?: OverlayEventHandler;
  onWillDismiss?: OverlayEventHandler;
  onWillPresent?: OverlayEventHandler;
  /** Any other event of the element (`@onIonModalDidDismiss`, `@onIonBreakpointDidChange`, ...). */
  [event: `on${string}`]: ((event: CustomEvent) => void) | undefined;
}

interface OverlayHost extends HTMLElement {
  dismiss(data?: unknown, role?: string): Promise<boolean>;
}

/**
 * Called by the wrapper instead of being forwarded by `ionBind`: they run after the wrapper's own state change
 * (@ionic/react `createInlineOverlayComponent` filters the same two).
 */
const SKIPPED = ['onDidDismiss', 'onWillPresent'] as const;

const anchors = new WeakMap<Element, HTMLElement>();

/**
 * The anchor an inline overlay is rendered in, also while core has moved the element under `ion-app` to present it.
 * @ionic/react finds what a modal's contents belong to through React context; Glimmer has none, so a routed outlet
 * inside a presented modal goes from the modal back to its anchor to find the page it is rendered in.
 */
export function overlayAnchor(overlay: Element): HTMLElement | undefined {
  return anchors.get(overlay);
}

/**
 * Shared base of `IonModal`, `IonPopover`, `IonAlert`, `IonActionSheet`, `IonLoading`, `IonToast`
 * (@ionic/react `createInlineOverlayComponent`, DESIGN §6.3).
 *
 * The overlay element sits in a hidden anchor `div`. Core's `CoreDelegate` moves the element under `ion-app` (or
 * `body`) while presented, leaves a comment in the anchor and puts it back on dismiss. The anchor is what Glimmer
 * owns, so destroying the wrapper removes a node that never moves; the `setup` teardown deals with the element
 * when it is somewhere else at that moment. The anchor is `hidden` (not `display: contents`) so core's sheet-modal
 * "page only holds the modal" check, which skips hidden children, treats it as React's `<template>` marker.
 *
 * Block contents render only while open (`ionMount` / `willPresent` → `didDismiss`) or with `@keepContentsMounted`.
 */
export default class InlineOverlay<S> extends Component<S> {
  @tracked isOpen = false;

  readonly skipped = SKIPPED;

  /** Untracked mirror of `isOpen`, read in teardown. */
  private open = false;
  private el: OverlayHost | undefined;
  private wrapper: HTMLElement | undefined;

  private get overlayArgs(): InlineOverlayArgs & {
    keepContentsMounted?: boolean;
  } {
    return this.args;
  }

  get renderContents(): boolean {
    return this.isOpen || Boolean(this.overlayArgs.keepContentsMounted);
  }

  private setOpen(value: boolean): void {
    this.open = value;
    if (this.isOpen !== value) this.isOpen = value;
  }

  setup = modifier((element: HTMLElement) => {
    const el = element as OverlayHost;
    const anchor = el.parentElement;
    this.el = el;
    if (anchor) anchors.set(el, anchor);

    const onMount = (event: Event) => {
      if (event.target !== el) return;
      this.setOpen(true);
    };
    const onWillPresent = (event: Event) => {
      if (event.target !== el) return;
      this.setOpen(true);
      this.overlayArgs.onWillPresent?.(
        event as CustomEvent<OverlayEventDetail>,
      );
    };
    const onDidDismiss = (event: Event) => {
      if (event.target !== el) return;
      // Glimmer removes the contents from the overlay element, so the wrapper has to be its direct child again
      // (a scoped overlay's slot relocation can nest it deeper). One already in place is left alone, so it keeps
      // its order against core's own nodes.
      const wrapper = this.wrapper;
      if (wrapper && wrapper.parentElement !== el) el.append(wrapper);
      this.setOpen(false);
      this.overlayArgs.onDidDismiss?.(event as CustomEvent<OverlayEventDetail>);
    };

    el.addEventListener('ionMount', onMount);
    el.addEventListener('willPresent', onWillPresent);
    el.addEventListener('didDismiss', onDidDismiss);

    return () => {
      el.removeEventListener('ionMount', onMount);
      el.removeEventListener('willPresent', onWillPresent);
      el.removeEventListener('didDismiss', onDidDismiss);
      if (this.el === el) this.el = undefined;
      anchors.delete(el);

      // Destroyed while open (the parent left an `{{#if}}`, a route change, ...): dismiss without our callbacks,
      // which were just removed (`ionBind` removes the event args the same way).
      if (this.open) {
        this.open = false;
        el.dismiss().catch(() => undefined);
      }
      // Presented (or moved by the app) elsewhere: Glimmer only removes the anchor, so remove the element too.
      if (el.isConnected && el.parentElement !== anchor) el.remove();
    };
  });

  registerWrapper = modifier((wrapper: HTMLElement) => {
    this.wrapper = wrapper;
    return () => {
      if (this.wrapper === wrapper) this.wrapper = undefined;
    };
  });
}
