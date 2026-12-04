import EmberApp from 'ember-strict-application-resolver';
import EmberRouter from '@ember/routing/router';
import './setup.ts';

/**
 * The docs site's live demo. Ember's `hash` location, so a static host (GitHub Pages) serves every deep link from
 * one `index.html`: `#/components/buttons`. Each tab keeps its own page stack (`templates/tabs.gts`).
 */
class Router extends EmberRouter {
  location = 'hash';
  rootURL = '/';
}

export class App extends EmberApp {
  modules = {
    './router': Router,
    ...import.meta.glob('./services/**/*', { eager: true }),
    ...import.meta.glob('./routes/**/*', { eager: true }),
    ...import.meta.glob('./templates/**/*', { eager: true }),
  };
}

Router.map(function () {
  this.route('tabs', { path: '/' }, function () {
    // Sibling routes, not nested ones: a list and its detail pages share the tab's stack, as React's flat routes do.
    this.route('components');
    this.route('component', { path: 'components/:name' });
    this.route('navigation');
    this.route('nav-item', { path: 'navigation/item/:id' });
    this.route('nav-slow', { path: 'navigation/slow/:id' });
    this.route('nav-relative', { path: 'navigation/relative' });
    this.route('overlays');
    this.route('settings');
  });
  this.route('not-found', { path: '/*path' });
});
