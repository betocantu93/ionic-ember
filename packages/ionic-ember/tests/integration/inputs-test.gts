import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, typeIn, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import type {
  CheckboxChangeEventDetail,
  DatetimeChangeEventDetail,
  InputInputEventDetail,
  InputOtpInputEventDetail,
  RadioGroupChangeEventDetail,
  RangeChangeEventDetail,
  SearchbarInputEventDetail,
  SegmentChangeEventDetail,
  SelectChangeEventDetail,
  TextareaInputEventDetail,
  ToggleChangeEventDetail,
} from '@ionic/core/components';
import IonPage from '#src/components/ion-page.gts';
import IonBackButton from '#src/components/ion-back-button.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import IonItem from '#src/components/routing/ion-item.gts';
import {
  IonButtons,
  IonCheckbox,
  IonContent,
  IonDatetime,
  IonHeader,
  IonInput,
  IonInputOtp,
  IonLabel,
  IonRadio,
  IonRadioGroup,
  IonRange,
  IonSearchbar,
  IonSegment,
  IonSegmentButton,
  IonSelect,
  IonSelectOption,
  IonTextarea,
  IonTitle,
  IonToggle,
  IonToolbar,
} from '#src/components/generated/index.ts';
import { hydrated } from '../helpers/wait-for-ion.ts';

/** `test/base/src/pages/Inputs.tsx`: each control's value lives in tracked state, updated from its events. */
class Inputs extends Component {
  @tracked checkbox = false;
  @tracked toggle = false;
  @tracked input = '';
  @tracked inputOtp = '';
  @tracked range = { lower: 30, upper: 70 };
  @tracked textarea = '';
  @tracked searchbar = '';
  @tracked datetime = '';
  @tracked radio = 'red';
  @tracked segment = 'dogs';
  @tracked select = 'apples';

  // States
  @tracked isDisabled = false;
  @tracked isReadonly = false;

  reset = () => {
    this.checkbox = false;
    this.toggle = false;
    this.input = '';
    this.inputOtp = '';
    this.range = { lower: 30, upper: 70 };
    this.textarea = '';
    this.searchbar = '';
    this.datetime = '';
    this.radio = 'red';
    this.segment = 'dogs';
    this.select = 'apples';
  };

  set = () => {
    this.checkbox = true;
    this.toggle = true;
    this.input = 'Hello World';
    this.inputOtp = '1234';
    this.range = { lower: 10, upper: 90 };
    this.textarea = 'Lorem Ipsum';
    this.searchbar = 'Search Query';
    this.datetime = '2019-01-31';
    this.radio = 'blue';
    this.segment = 'cats';
    this.select = 'bananas';
  };

  toggleDisable = () => {
    this.isDisabled = !this.isDisabled;
  };

  toggleReadonly = () => {
    this.isReadonly = !this.isReadonly;
  };

  onSegment = (e: CustomEvent<SegmentChangeEventDetail>) => {
    if (typeof e.detail.value === 'string') this.segment = e.detail.value;
  };
  onSearchbar = (e: CustomEvent<SearchbarInputEventDetail>) => {
    this.searchbar = e.detail.value!;
  };
  onCheckbox = (e: CustomEvent<CheckboxChangeEventDetail>) => {
    this.checkbox = e.detail.checked;
  };
  onToggle = (e: CustomEvent<ToggleChangeEventDetail>) => {
    this.toggle = e.detail.checked;
  };
  onInput = (e: CustomEvent<InputInputEventDetail>) => {
    this.input = e.detail.value!;
  };
  onInputOtp = (e: CustomEvent<InputOtpInputEventDetail>) => {
    this.inputOtp = e.detail.value ?? '';
  };
  onRange = (e: CustomEvent<RangeChangeEventDetail>) => {
    this.range = e.detail.value as { lower: number; upper: number };
  };
  onTextarea = (e: CustomEvent<TextareaInputEventDetail>) => {
    this.textarea = e.detail.value!;
  };
  onDatetime = (e: CustomEvent<DatetimeChangeEventDetail>) => {
    const value = e.detail.value;
    if (typeof value === 'string') this.datetime = value;
  };
  onRadio = (e: CustomEvent<RadioGroupChangeEventDetail<string>>) => {
    this.radio = e.detail.value;
  };
  onSelect = (e: CustomEvent<SelectChangeEventDetail<string>>) => {
    this.select = e.detail.value;
  };

  get rangeText(): string {
    return JSON.stringify(this.range);
  }

  <template>
    <IonPage data-pageid="inputs">
      <IonHeader @translucent={{true}}>
        <IonToolbar>
          <IonButtons slot="start">
            <IonBackButton />
          </IonButtons>
          <IonTitle>Inputs</IonTitle>
        </IonToolbar>
        <IonToolbar>
          <IonSegment
            @value={{this.segment}}
            @onIonChange={{this.onSegment}}
            @disabled={{this.isDisabled}}
          >
            <IonSegmentButton @value="dogs">
              <IonLabel>Dogs</IonLabel>
            </IonSegmentButton>
            <IonSegmentButton @value="cats">
              <IonLabel>Cats</IonLabel>
            </IonSegmentButton>
          </IonSegment>
        </IonToolbar>
        <IonToolbar>
          <IonSearchbar
            @value={{this.searchbar}}
            @onIonInput={{this.onSearchbar}}
            @disabled={{this.isDisabled}}
          />
        </IonToolbar>
      </IonHeader>

      <IonContent @fullscreen={{true}}>
        <IonHeader @collapse="condense">
          <IonToolbar>
            <IonTitle @size="large">Inputs</IonTitle>
          </IonToolbar>
        </IonHeader>

        <IonItem>
          <IonCheckbox
            @checked={{this.checkbox}}
            @onIonChange={{this.onCheckbox}}
            @disabled={{this.isDisabled}}
          >
            Checkbox
          </IonCheckbox>
        </IonItem>

        <IonItem>
          <IonToggle
            @checked={{this.toggle}}
            @onIonChange={{this.onToggle}}
            @disabled={{this.isDisabled}}
          >
            Toggle
          </IonToggle>
        </IonItem>

        <IonItem>
          <IonInput
            @value={{this.input}}
            @onIonInput={{this.onInput}}
            @label="Input"
            @disabled={{this.isDisabled}}
            @readonly={{this.isReadonly}}
          />
        </IonItem>

        <IonItem>
          <IonInputOtp
            @value={{this.inputOtp}}
            @onIonInput={{this.onInputOtp}}
            @disabled={{this.isDisabled}}
            @readonly={{this.isReadonly}}
          />
        </IonItem>

        <IonItem>
          <IonRange
            @label="Range"
            @dualKnobs={{true}}
            @min={{0}}
            @max={{100}}
            @value={{this.range}}
            @onIonChange={{this.onRange}}
            @disabled={{this.isDisabled}}
          />
        </IonItem>

        <IonItem>
          <IonTextarea
            @value={{this.textarea}}
            @onIonInput={{this.onTextarea}}
            @label="Textarea"
            @disabled={{this.isDisabled}}
            @readonly={{this.isReadonly}}
          />
        </IonItem>

        <IonItem>
          <IonLabel>Datetime</IonLabel>
          <IonDatetime
            @value={{this.datetime}}
            @onIonChange={{this.onDatetime}}
            @disabled={{this.isDisabled}}
            @readonly={{this.isReadonly}}
          />
        </IonItem>

        <IonRadioGroup @value={{this.radio}} @onIonChange={{this.onRadio}}>
          <IonItem>
            <IonRadio @value="red" @disabled={{this.isDisabled}}>Red</IonRadio>
          </IonItem>
          <IonItem>
            <IonRadio
              @value="green"
              @disabled={{this.isDisabled}}
            >Green</IonRadio>
          </IonItem>
          <IonItem>
            <IonRadio
              @value="blue"
              @disabled={{this.isDisabled}}
            >Blue</IonRadio>
          </IonItem>
        </IonRadioGroup>

        <IonItem>
          <IonSelect
            @value={{this.select}}
            @onIonChange={{this.onSelect}}
            @label="Select"
            @disabled={{this.isDisabled}}
          >
            <IonSelectOption @value="apples">Apples</IonSelectOption>
            <IonSelectOption @value="bananas">Bananas</IonSelectOption>
          </IonSelect>
        </IonItem>

        <div class="ion-padding">
          Checkbox:
          {{this.checkbox}}<br />
          Toggle:
          {{this.toggle}}<br />
          Input:
          <span id="input-ref">{{this.input}}</span><br />
          Input OTP:
          <span id="input-otp-ref">{{this.inputOtp}}</span><br />
          Range:
          {{this.rangeText}}<br />
          Textarea:
          <span id="textarea-ref">{{this.textarea}}</span><br />
          Searchbar:
          <span id="searchbar-ref">{{this.searchbar}}</span><br />
          Datetime:
          {{this.datetime}}<br />
          Radio Group:
          {{this.radio}}<br />
          Segment:
          {{this.segment}}<br />
          Select:
          {{this.select}}<br />

          <br />

          <IonButton @expand="block" {{on "click" this.reset}} id="reset">Reset
            Values</IonButton>
          <IonButton @expand="block" {{on "click" this.set}} id="set">Set Values</IonButton>
          <IonButton
            @expand="block"
            {{on "click" this.toggleDisable}}
            id="disable"
          >Toggle Disabled</IonButton>
          <IonButton
            @expand="block"
            {{on "click" this.toggleReadonly}}
            id="readonly"
          >Toggle Readonly</IonButton>
        </div>
      </IonContent>
    </IonPage>
  </template>
}

/** `cy.get(selector).should('have.prop', prop)`. */
function prop(selector: string, name: string): unknown {
  const el = document.querySelector(selector);
  if (!el) throw new Error(`${selector} not found`);
  return (el as unknown as Record<string, unknown>)[name];
}

/** Waits for `cy.get(selector).should('have.attr', name)` (Stencil reflects on its next render). */
async function hasAttr(selector: string, name: string): Promise<boolean> {
  try {
    await waitUntil(
      () => document.querySelector(selector)?.hasAttribute(name),
      {
        timeout: 2000,
      },
    );
    return true;
  } catch {
    return false;
  }
}

/** Waits for `cy.get(selector).should('have.text', text)`. */
async function hasText(selector: string, text: string): Promise<string> {
  await waitUntil(
    () => document.querySelector(selector)?.textContent === text,
    {
      timeout: 2000,
    },
  ).catch(() => undefined);
  return document.querySelector(selector)?.textContent ?? '';
}

/**
 * `cy.type(text)`: one key at a time into whichever element has focus, as a keyboard does (`ion-input-otp` moves
 * focus to the next box after each character).
 */
async function typeKeys(start: HTMLElement, text: string): Promise<void> {
  start.focus();
  for (const char of text) {
    const active = document.activeElement;
    const target =
      active instanceof HTMLElement &&
      (active instanceof HTMLInputElement ||
        active instanceof HTMLTextAreaElement)
        ? active
        : start;
    await typeIn(target, char);
  }
}

async function renderInputs(element: ParentNode): Promise<void> {
  await render(<template><Inputs /></template>);
  for (const el of Array.from(
    element.querySelectorAll(
      'ion-checkbox, ion-toggle, ion-input, ion-input-otp, ion-range, ion-textarea, ion-searchbar, ion-datetime, ion-radio-group, ion-segment, ion-select, ion-button',
    ),
  ))
    await hydrated(el);
}

module('inputs | Inputs', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(async function (this: RenderingTestContext) {
    await renderInputs(this.element);
  });

  module('basic functionality', function () {
    test('should have default value', function (assert) {
      assert.false(prop('ion-checkbox', 'checked'));
      assert.false(prop('ion-toggle', 'checked'));
      assert.strictEqual(prop('ion-input', 'value'), '');
      assert.strictEqual(prop('ion-input-otp', 'value'), '');
      assert.deepEqual(prop('ion-range', 'value'), { lower: 30, upper: 70 });
      assert.strictEqual(prop('ion-textarea', 'value'), '');
      assert.strictEqual(prop('ion-searchbar', 'value'), '');
      assert.strictEqual(prop('ion-datetime', 'value'), '');
      assert.strictEqual(prop('ion-radio-group', 'value'), 'red');
      assert.strictEqual(prop('ion-segment', 'value'), 'dogs');
      assert.strictEqual(prop('ion-select', 'value'), 'apples');
    });

    test('should set/reset values', async function (assert) {
      await click('ion-button#set');

      assert.true(prop('ion-checkbox', 'checked'));
      assert.true(prop('ion-toggle', 'checked'));
      assert.strictEqual(prop('ion-input', 'value'), 'Hello World');
      assert.strictEqual(prop('ion-input-otp', 'value'), '1234');
      assert.deepEqual(prop('ion-range', 'value'), { lower: 10, upper: 90 });
      assert.strictEqual(prop('ion-textarea', 'value'), 'Lorem Ipsum');
      assert.strictEqual(prop('ion-searchbar', 'value'), 'Search Query');
      assert.strictEqual(prop('ion-datetime', 'value'), '2019-01-31');
      assert.strictEqual(prop('ion-radio-group', 'value'), 'blue');
      assert.strictEqual(prop('ion-segment', 'value'), 'cats');
      assert.strictEqual(prop('ion-select', 'value'), 'bananas');

      await click('ion-button#reset');

      assert.false(prop('ion-checkbox', 'checked'));
      assert.false(prop('ion-toggle', 'checked'));
      assert.strictEqual(prop('ion-input', 'value'), '');
      assert.strictEqual(prop('ion-input-otp', 'value'), '');
      assert.deepEqual(prop('ion-range', 'value'), { lower: 30, upper: 70 });
      assert.strictEqual(prop('ion-textarea', 'value'), '');
      assert.strictEqual(prop('ion-searchbar', 'value'), '');
      assert.strictEqual(prop('ion-datetime', 'value'), '');
      assert.strictEqual(prop('ion-radio-group', 'value'), 'red');
      assert.strictEqual(prop('ion-segment', 'value'), 'dogs');
      assert.strictEqual(prop('ion-select', 'value'), 'apples');
    });

    test('should reflect props when component has a default value', async function (assert) {
      // Disable inputs
      await click('ion-button#disable');

      // Disabled prop
      assert.true(await hasAttr('ion-input', 'disabled'), 'ion-input');
      assert.true(await hasAttr('ion-input-otp', 'disabled'), 'ion-input-otp');
      assert.true(await hasAttr('ion-textarea', 'disabled'), 'ion-textarea');

      // Reset disabled state and set readonly state
      await click('ion-button#disable');
      await click('ion-button#readonly');

      // Readonly prop
      assert.true(await hasAttr('ion-input', 'readonly'), 'ion-input');
      assert.true(await hasAttr('ion-input-otp', 'readonly'), 'ion-input-otp');
      assert.true(await hasAttr('ion-textarea', 'readonly'), 'ion-textarea');
    });
  });

  module('updating text input refs', function () {
    test('typing into input should update ref', async function (assert) {
      await typeKeys(document.querySelector('ion-input input')!, 'Hello Input');

      assert.strictEqual(
        await hasText('#input-ref', 'Hello Input'),
        'Hello Input',
      );
    });

    test('typing into input-otp should update ref', async function (assert) {
      await typeKeys(
        document.querySelectorAll<HTMLElement>('ion-input-otp input')[0]!,
        '1234',
      );

      assert.strictEqual(await hasText('#input-otp-ref', '1234'), '1234');
    });

    test('typing into searchbar should update ref', async function (assert) {
      await typeKeys(
        document.querySelector('ion-searchbar input')!,
        'Hello Searchbar',
      );

      assert.strictEqual(
        await hasText('#searchbar-ref', 'Hello Searchbar'),
        'Hello Searchbar',
      );
    });

    test('typing into textarea should update ref', async function (assert) {
      await typeKeys(
        document.querySelector('ion-textarea textarea')!,
        'Hello Textarea',
      );

      assert.strictEqual(
        await hasText('#textarea-ref', 'Hello Textarea'),
        'Hello Textarea',
      );
    });
  });
});
