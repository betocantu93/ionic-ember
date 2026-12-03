import Component from '@glimmer/component';
import { getOwner } from '@ember/owner';
import type Owner from '@ember/owner';
import { modifier } from 'ember-modifier';
import { ionBind } from 'ionic-ember';
import type { AnimationBuilder } from 'ionic-ember';
import type { ComponentLike } from '@glint/template';
import { defineCustomElement } from '@ionic/core/components/ion-router-outlet.js';
import { setupIonicRouter } from '../setup.ts';
import type IonRouterService from '../services/ion-router.ts';
import type { OutletRegistration } from '../services/ion-router.ts';
import type { ViewItem } from '../core/view-item.ts';
import type { RouterOutletLike } from '../core/transition.ts';

defineCustomElement();

export interface IonRouterOutletSignature {
  Element: HTMLIonRouterOutletElement;
  Args: {
    swipeGesture?: boolean;
    animated?: boolean;
    animation?: AnimationBuilder;
    mode?: 'ios' | 'md';
    /** The outlet is itself the page of the view it is rendered in (React's `ionPage`). */
    ionPage?: boolean;
    /** Render the children of this route instead of detecting the parent from the DOM. */
    parentRoute?: string;
    id?: string | null;
  };
}

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type RouteTemplate = ComponentLike<{ Args: { model: any; controller: any } }>;

/**
 * Routed `<ion-router-outlet>` (DESIGN 9.5): renders the views of its level of the Ember route hierarchy as a
 * stack, each route template invoked directly with `@model` and `@controller`, and animates between them. Route
 * templates should have an `<IonPage>` as their root element.
 */
export default class IonRouterOutlet extends Component<IonRouterOutletSignature> {
  service: IonRouterService;
  outlet: OutletRegistration;

  constructor(owner: Owner, args: IonRouterOutletSignature['Args']) {
    super(owner, args);
    this.service = setupIonicRouter(getOwner(this) as Owner);
    this.outlet = this.service.registerOutlet({
      parentRoute: () => this.args.parentRoute,
      animation: () => this.args.animation,
    });
  }

  willDestroy(): void {
    super.willDestroy();
    this.service.unregisterOutlet(this.outlet);
  }

  get views(): ViewItem[] {
    return this.service.viewsOf(this.outlet);
  }

  get outletProps(): Record<string, unknown> {
    const { swipeGesture, animated, animation, mode, id } = this.args;
    const out: Record<string, unknown> = {};
    if (swipeGesture !== undefined) out['swipeGesture'] = swipeGesture;
    if (animated !== undefined) out['animated'] = animated;
    if (animation !== undefined) out['animation'] = animation;
    if (mode !== undefined) out['mode'] = mode;
    if (id !== undefined && id !== null) out['id'] = id;
    return out;
  }

  componentOf = (view: ViewItem): RouteTemplate =>
    view.level.component as RouteTemplate;

  setup = modifier((el: HTMLIonRouterOutletElement) => {
    if (this.args.ionPage) {
      el.classList.add('ion-page');
      const registration = this.service.registerIonPage(el);
      this.service.connectOutlet(
        this.outlet,
        el as unknown as RouterOutletLike,
      );
      return () => registration?.unregister();
    }
    this.service.connectOutlet(this.outlet, el as unknown as RouterOutletLike);
    return undefined;
  });

  <template>
    <ion-router-outlet
      {{this.setup}}
      {{ionBind this.outletProps}}
      ...attributes
    >
      {{#each this.views key="id" as |view|}}
        <span hidden data-ion-view={{view.id}}></span>
        {{#let (this.componentOf view) as |RouteComponent|}}
          <RouteComponent
            @model={{view.model}}
            @controller={{view.level.controller}}
          />
        {{/let}}
      {{/each}}
    </ion-router-outlet>
  </template>
}
