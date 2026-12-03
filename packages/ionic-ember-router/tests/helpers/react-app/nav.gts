/** React Router's `useNavigate()` for the ported pages: Ember router calls, no Ionic params staged. */
import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type RouterService from '@ember/routing/router-service';
import { IonButton } from 'ionic-ember';
import type IonRouterService from '#src/services/ion-router.ts';

interface NavigateButtonSignature {
  Element: HTMLIonButtonElement;
  /** `@to`: a URL (`navigate(url)`), or `@delta` for `navigate(-n)`. `@replace`: `navigate(url, { replace: true })`. */
  Args: { to?: string; delta?: number; replace?: boolean };
  Blocks: { default: [] };
}

export class NavigateButton extends Component<NavigateButtonSignature> {
  @service('router') declare router: RouterService;
  @service('ion-router') declare ionRouter: IonRouterService;

  navigate = (): void => {
    const { to, delta, replace } = this.args;
    if (delta !== undefined) this.ionRouter.history.go(delta);
    else if (to !== undefined) {
      if (replace) void this.router.replaceWith(to);
      else void this.router.transitionTo(to);
    }
  };

  <template>
    <IonButton {{on "click" this.navigate}} ...attributes>{{yield}}</IonButton>
  </template>
}
