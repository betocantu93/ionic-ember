import EmberApp from 'ember-strict-application-resolver';
import EmberRouter from '@ember/routing/router';
import PageTitleService from 'ember-page-title/services/page-title';
import './setup.ts';
import { routing } from '../tests/helpers/react-app/routing.gts';
import {
  nestedOutlet,
  nestedOutlet2,
} from '../tests/helpers/react-app/nested-outlet.gts';
import { nestedParams } from '../tests/helpers/react-app/nested-params.gts';
import { modalAriaHidden } from '../tests/helpers/react-app/overlays.gts';
import { contentChangeNavigation } from '../tests/helpers/react-app/misc.gts';
import { replaceAction } from '../tests/helpers/react-app/small.gts';
import { modulesOf } from './react/feature.ts';
import { swipeToGoBack, params } from './react/swipe-to-go-back.gts';
import { paramSwipeBack } from './react/param-swipe-back.gts';
import { replaceSibling, splatSibling } from './react/sibling.gts';

/**
 * Demo app for the e2e suite (`/e2e`): real browser history, iOS mode, animations on (`setup.ts`). Pages follow the
 * URL paths of `IONIC/packages/react-router/test/base` where a scenario is shared.
 */

/** Pages of `@ionic/react-router`'s test app (`react-router/test/base/src/App.tsx`), at the same paths. */
const features = [
  routing,
  nestedOutlet,
  nestedOutlet2,
  nestedParams,
  modalAriaHidden,
  contentChangeNavigation,
  replaceAction,
  swipeToGoBack,
  params,
  paramSwipeBack,
  replaceSibling,
  splatSibling,
];

class Router extends EmberRouter {
  location = 'history';
  rootURL = '/';
}

export class App extends EmberApp {
  modules = {
    './router': Router,
    './services/page-title': PageTitleService,
    ...import.meta.glob('./services/**/*', { eager: true }),
    ...import.meta.glob('./routes/**/*', { eager: true }),
    ...import.meta.glob('./templates/**/*', { eager: true }),
    ...modulesOf(features),
  };
}

Router.map(function () {
  this.route('page2');
  this.route('page3');
  this.route('item', { path: '/item/:id' });
  // A model hook that takes 1.2 s: the push shows templates/slow-loading.gts at once (DESIGN 9.7.1).
  this.route('slow', { path: '/slow/:id' });
  // Also `pages/tabs/Tabs.tsx` of the react-router test app.
  this.route('tabs', function () {
    this.route('tab1');
    this.route('tab1-child', { path: 'tab1/child' });
    this.route('tab1-child2', { path: 'tab1/child2' });
    this.route('tab2');
  });
  this.route('other');
  for (const feature of features) feature.map.call(this);
});
