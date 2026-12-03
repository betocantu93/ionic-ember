import { setupIonicEmber } from 'ionic-ember';
import '@ionic/core/css/ionic.bundle.css';
import { hasPendingWaiters } from '@ember/test-waiters';

// For the e2e suite: true once no page transition is running (the router registers a test waiter; dev builds only).
(
  window as unknown as { __ionicEmberSettled: () => boolean }
).__ionicEmberSettled = () => !hasPendingWaiters();

/**
 * iOS mode unless the URL picks one: like upstream's specs, a URL can set the mode (`?ionic:mode=md`) or turn
 * animations off (`?ionic:_testing=true`), which core reads from the URL when the app config does not set them.
 */
const urlMode = new URLSearchParams(window.location.search).get('ionic:mode');
setupIonicEmber(urlMode === 'ios' || urlMode === 'md' ? {} : { mode: 'ios' });
