/** Port of `react-router/test/base/tests/e2e/specs/cross-route-navigation.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  assertIonPageDoesNotExist,
  browserBack,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { routing } from '../helpers/react-app/routing.gts';
import { multipleTabs } from '../helpers/react-app/small.gts';

module('cross-route-navigation | Cross-Route Navigation', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, routing, multipleTabs);
  });

  test('should navigate from home to routing and back correctly', async function () {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    await browserBack();
    assertIonPageVisible('home');
  });

  test('should navigate from home to multiple-tabs correctly', async function () {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Multiple Tabs');
    assertIonPageVisible('PageA');
  });

  test('should navigate home -> routing -> back -> routing again', async function () {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    await browserBack();
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
  });

  test('should navigate home -> multiple-tabs -> back -> multiple-tabs again', async function () {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Multiple Tabs');
    assertIonPageVisible('PageA');
    await browserBack();
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Multiple Tabs');
    assertIonPageVisible('PageA');
  });

  test('should navigate home -> routing -> home -> multiple-tabs without stale views', async function (assert) {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    assert.true(currentURL().includes('/routing/tabs/home'));
    await browserBack();
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Multiple Tabs');
    assertIonPageVisible('PageA');
    assert.true(currentURL().includes('/multiple-tabs/tab1/pagea'));
    assertIonPageDoesNotExist('home-page');
  });

  test('should navigate home -> multiple-tabs -> home -> routing without stale views', async function (assert) {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Multiple Tabs');
    assertIonPageVisible('PageA');
    assert.true(currentURL().includes('/multiple-tabs/tab1/pagea'));
    await browserBack();
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    assert.true(currentURL().includes('/routing/tabs/home'));
    assertIonPageDoesNotExist('PageA');
  });

  test('should not have overlay issues when navigating between different routes', async function () {
    await visit('/');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    await browserBack();
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Multiple Tabs');
    assertIonPageVisible('PageA');
    await browserBack();
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    assertIonPageDoesNotExist('PageA');
  });
});
