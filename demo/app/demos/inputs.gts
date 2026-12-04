import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  IonList,
  IonItem,
  IonInput,
  IonInputPasswordToggle,
  IonTextarea,
  IonInputOtp,
  IonSearchbar,
  IonLabel,
  IonIcon,
  IonText,
} from 'ionic-ember';
import { mailOutline, personOutline } from 'ionicons/icons';

type Value = string | number | null | undefined;
const text = (value: Value): string => (value ?? '').toString();

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const FRUITS = [
  'Apple',
  'Apricot',
  'Banana',
  'Blueberry',
  'Cherry',
  'Mango',
  'Orange',
  'Pear',
];

export default class InputsDemo extends Component {
  @tracked name = '';
  @tracked city = '';
  @tracked email = '';
  @tracked emailTouched = false;
  @tracked username = '';
  @tracked search = 'Ionic';
  @tracked quantity = '1';
  @tracked password = '';
  @tracked bio = '';
  @tracked code = '';
  @tracked completed = '';
  @tracked query = '';

  setName = (value: Value) => (this.name = text(value));
  setCity = (value: Value) => (this.city = text(value));
  setEmail = (value: Value) => (this.email = text(value));
  touchEmail = () => (this.emailTouched = true);
  setUsername = (value: Value) => (this.username = text(value));
  setSearch = (value: Value) => (this.search = text(value));
  setQuantity = (value: Value) => (this.quantity = text(value));
  setPassword = (value: Value) => (this.password = text(value));
  setBio = (value: Value) => (this.bio = text(value));
  setCode = (value: Value) => {
    this.code = text(value);
    if (this.code.length < 4) this.completed = '';
  };
  complete = (event: CustomEvent<{ value?: Value }>) =>
    (this.completed = text(event.detail.value));
  setQuery = (value: Value) => (this.query = text(value));

  get emailValid(): boolean {
    return EMAIL.test(this.email);
  }

  get emailState(): string {
    if (!this.email) return 'empty';
    return this.emailValid ? 'valid' : 'invalid';
  }

  /** Core shows `errorText` only while the input has both `ion-touched` and `ion-invalid`. */
  get emailClass(): string {
    if (!this.emailTouched) return '';
    return this.emailValid
      ? 'ion-touched ion-valid'
      : 'ion-touched ion-invalid';
  }

  get passwordMask(): string {
    return '•'.repeat(this.password.length);
  }

  get fruits(): string[] {
    const q = this.query.trim().toLowerCase();
    return q
      ? FRUITS.filter((fruit) => fruit.toLowerCase().includes(q))
      : FRUITS;
  }

  <template>
    <div class="demo-section">
      <h2>Label placement</h2>
    </div>
    <IonList>
      <IonItem>
        <IonInput
          label="Start"
          placeholder="Ada Lovelace"
          @value={{this.name}}
          @onUpdate={{this.setName}}
        />
      </IonItem>
      <IonItem>
        <IonInput
          label="Floating"
          @labelPlacement="floating"
          @value={{this.city}}
          @onUpdate={{this.setCity}}
        />
      </IonItem>
      <IonItem>
        <IonInput
          label="Stacked"
          @labelPlacement="stacked"
          placeholder="Placeholder"
        />
      </IonItem>
      <IonItem>
        <IonInput
          label="Fixed width"
          @labelPlacement="fixed"
          placeholder="Aligned values"
        />
      </IonItem>
      <IonItem>
        <IonInput placeholder="Your name">
          <div slot="label">Label slot
            <IonText color="danger">(required)</IonText></div>
        </IonInput>
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="name">name: "{{this.name}}" · city: "{{this.city}}"</p>

      <h2>Fill and shape</h2>
      <IonText color="medium"><p class="demo-note">Material only: iOS draws
          these as plain inputs.</p></IonText>
      <div class="demo-stack">
        <IonInput
          fill="solid"
          label="Solid"
          @labelPlacement="floating"
          @helperText="Helper text"
        />
        <IonInput
          fill="outline"
          label="Outline"
          @labelPlacement="floating"
          placeholder="Placeholder"
        />
        <IonInput
          fill="outline"
          shape="round"
          label="Round"
          @labelPlacement="floating"
        />
      </div>

      <h2>Helper, error text and counter</h2>
    </div>
    <IonList>
      <IonItem>
        <IonInput
          type="email"
          label="Email"
          @labelPlacement="stacked"
          placeholder="you@example.com"
          @helperText="Checked when you leave the field"
          @errorText="Enter a valid email"
          class={{this.emailClass}}
          @value={{this.email}}
          @onUpdate={{this.setEmail}}
          @onIonBlur={{this.touchEmail}}
        >
          <IonIcon slot="start" @icon={{mailOutline}} aria-hidden="true" />
        </IonInput>
      </IonItem>
      <IonItem>
        <IonInput
          label="Username"
          @labelPlacement="stacked"
          @counter={{true}}
          @maxlength={{20}}
          @value={{this.username}}
          @onUpdate={{this.setUsername}}
        >
          <IonIcon slot="start" @icon={{personOutline}} aria-hidden="true" />
        </IonInput>
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="email">
        email: "{{this.email}}" ·
        {{this.emailState}}
        · username: "{{this.username}}"
      </p>

      <h2>Clear button and types</h2>
    </div>
    <IonList>
      <IonItem>
        <IonInput
          label="Search"
          @clearInput={{true}}
          @value={{this.search}}
          @onUpdate={{this.setSearch}}
        />
      </IonItem>
      <IonItem>
        <IonInput
          type="number"
          label="Quantity"
          @min={{1}}
          @max={{10}}
          @value={{this.quantity}}
          @onUpdate={{this.setQuantity}}
        />
      </IonItem>
      <IonItem>
        <IonInput
          type="password"
          label="Password"
          placeholder="At least 8 characters"
          @value={{this.password}}
          @onUpdate={{this.setPassword}}
        >
          <IonInputPasswordToggle slot="end" />
        </IonInput>
      </IonItem>
      <IonItem>
        <IonInput
          type="tel"
          label="Phone"
          placeholder="+1 555 0100"
          @inputmode="tel"
        />
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="types">
        search: "{{this.search}}" · quantity: "{{this.quantity}}" · password:
        {{this.passwordMask}}
      </p>

      <h2>IonTextarea</h2>
    </div>
    <IonList>
      <IonItem>
        <IonTextarea
          label="Bio"
          @labelPlacement="stacked"
          placeholder="Grows as you type"
          @autoGrow={{true}}
          @counter={{true}}
          @maxlength={{280}}
          @value={{this.bio}}
          @onUpdate={{this.setBio}}
        />
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value demo-pre" data-value="bio">bio: "{{this.bio}}"</p>

      <h2>IonInputOtp</h2>
      <IonInputOtp
        @value={{this.code}}
        @onUpdate={{this.setCode}}
        @onIonComplete={{this.complete}}
      >
        Didn't get a code? Try 1234.
      </IonInputOtp>
      <p class="demo-value" data-value="code">
        code: "{{this.code}}"{{#if this.completed}}
          · complete:
          {{this.completed}}{{/if}}
      </p>
      <IonInputOtp
        type="text"
        @length={{6}}
        separators="3"
        fill="solid"
        shape="soft"
        size="small"
      />

      <h2>IonSearchbar</h2>
    </div>
    <IonSearchbar
      placeholder="Search fruit"
      @showCancelButton="focus"
      @value={{this.query}}
      @onUpdate={{this.setQuery}}
    />
    <IonList>
      {{#each this.fruits as |fruit|}}
        <IonItem><IonLabel>{{fruit}}</IonLabel></IonItem>
      {{else}}
        <IonItem><IonLabel color="medium">No fruit matches "{{this.query}}"</IonLabel></IonItem>
      {{/each}}
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="query">query: "{{this.query}}" ·
        {{this.fruits.length}}
        results</p>
    </div>
  </template>
}
