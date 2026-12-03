import EmberApp from 'ember-strict-application-resolver';
import EmberRouter from '@ember/routing/router';
import PageTitleService from 'ember-page-title/services/page-title';
import { setupIonicEmber } from 'ionic-ember';
import '@ionic/core/css/ionic.bundle.css';
import { hasPendingWaiters } from '@ember/test-waiters';

// For the e2e suite: true once no page transition is running (the router registers a test waiter; dev builds only).
(window as unknown as { __ionicEmberSettled: () => boolean }).__ionicEmberSettled = () => !hasPendingWaiters();

/**
 * Demo app for the e2e suite (`/e2e`): real browser history, iOS mode, animations on. Pages follow the URL paths of
 * `IONIC/packages/react-router/test/base` where a scenario is shared.
 */
setupIonicEmber({ mode: 'ios' });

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
  };
}

Router.map(function () {
  this.route('page2');
  this.route('page3');
  this.route('item', { path: '/item/:id' });
  // A model hook that takes 1.2 s: the push shows templates/slow-loading.gts at once (DESIGN 9.7.1).
  this.route('slow', { path: '/slow/:id' });
  this.route('tabs', function () {
    this.route('tab1');
    this.route('tab1-child', { path: 'tab1/child' });
    this.route('tab2');
  });
  this.route('other');
});
