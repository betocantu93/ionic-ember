/**
 * Which core components get a generated wrapper.
 *
 * The generated set must equal the 72 components that @ionic/react generates
 * (`packages/react/src/components/components.ts`), minus `ion-nav` which is hand-written (React also overrides it).
 */

/** Core's own router. Not wrapped: Ember's router is used instead (same as React and Vue). */
export const EXCLUDED = ['ion-router', 'ion-route', 'ion-route-redirect'];

/** Wrapped by hand in `src/components/*.gts`. */
export const HAND_WRITTEN = [
  'ion-app',
  'ion-icon',
  'ion-nav',
  'ion-back-button',
  'ion-tabs',
  'ion-tab-bar',
  'ion-tab-button',
  'ion-router-outlet',
  'ion-router-link',
  'ion-breadcrumb',
  'ion-button',
  'ion-card',
  'ion-fab-button',
  'ion-item',
  'ion-item-option',
  'ion-modal',
  'ion-popover',
  'ion-alert',
  'ion-action-sheet',
  'ion-loading',
  'ion-toast',
];

/** Rendered by core inside other components; @ionic/react does not export them either. */
export const INTERNAL = [];

/** `@onUpdate` two-way bindings. Same table as `componentModels` of Vue's output target (`core/stencil.config.ts`). */
export const MODELS = {
  'ion-checkbox': { prop: 'checked', event: 'ionChange' },
  'ion-toggle': { prop: 'checked', event: 'ionChange' },
  'ion-datetime': { prop: 'value', event: 'ionChange' },
  'ion-radio-group': { prop: 'value', event: 'ionChange' },
  'ion-radio': { prop: 'value', event: 'ionChange' },
  'ion-segment': { prop: 'value', event: 'ionChange' },
  'ion-segment-button': { prop: 'value', event: 'ionChange' },
  'ion-select': { prop: 'value', event: 'ionChange' },
  'ion-accordion-group': { prop: 'value', event: 'ionChange' },
  'ion-input': { prop: 'value', event: 'ionInput' },
  'ion-input-otp': { prop: 'value', event: 'ionInput' },
  'ion-searchbar': { prop: 'value', event: 'ionInput' },
  'ion-textarea': { prop: 'value', event: 'ionInput' },
  'ion-range': { prop: 'value', event: 'ionInput' },
};

/** The React list, used to assert the generated set (a new core component must be noticed). */
export const EXPECTED_COUNT = 71;
