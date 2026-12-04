import Application from '@ember/application';
import EmberRouter from '@ember/routing/router';
import StrictApp from 'ember-strict-application-resolver';
import Resolver from 'ember-resolver';

/**
 * One app, three resolvers, picked with `?resolver=`:
 *
 * - `strict` (default): ember-strict-application-resolver, as RFC 1132 apps use it. No `slow_loading` / `broken_error`.
 * - `classic`: ember-resolver with the same modules, as the app blueprint uses it. Substates work.
 * - `strict-flagged`: the strict resolver with `moduleBasedResolver = true` added. Substates work, so that flag is the
 *   whole difference.
 */
const variant = new URLSearchParams(location.search).get('resolver') ?? 'strict';

class Router extends EmberRouter {
  location = 'hash';
  rootURL = '/';
}

Router.map(function () {
  this.route('slow');
  this.route('broken');
});

const modules = {
  './router': Router,
  ...import.meta.glob('./routes/*', { eager: true }),
  ...import.meta.glob('./templates/*', { eager: true }),
};

class StrictAppFlagged extends StrictApp {
  modules = modules;
  #strict = this.Resolver;
  Resolver = { create: (props) => Object.assign(this.#strict.create(props), { moduleBasedResolver: true }) };
}

class StrictAppPlain extends StrictApp {
  modules = modules;
}

/** ember-resolver wants `<modulePrefix>/<type>/<name>` keys. */
const prefixed = Object.fromEntries(
  Object.entries(modules).map(([key, value]) => [`repro/${key.slice(2).replace(/\.\w+$/, '')}`, value]),
);

class ClassicApp extends Application {
  modulePrefix = 'repro';
  Resolver = Resolver.withModules(prefixed);
}

const App = { strict: StrictAppPlain, classic: ClassicApp, 'strict-flagged': StrictAppFlagged }[variant];
if (!App) throw new Error(`unknown resolver variant: ${variant}`);

window.__variant = variant;
App.create({});
