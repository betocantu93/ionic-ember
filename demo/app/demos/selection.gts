import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { fn } from '@ember/helper';
import {
  IonList,
  IonItem,
  IonLabel,
  IonCheckbox,
  IonRadioGroup,
  IonRadio,
  IonToggle,
  IonRange,
  IonIcon,
  IonSelect,
  IonSelectOption,
  IonSegment,
  IonSegmentButton,
  IonSegmentView,
  IonSegmentContent,
} from 'ionic-ember';
import { sunnyOutline, sunny, list, grid } from 'ionicons/icons';

type Price = { lower: number; upper: number };
const TOPPINGS = ['Cheese', 'Mushrooms', 'Olives'];

export default class SelectionDemo extends Component {
  @tracked toppings: string[] = ['Cheese'];
  @tracked plan = 'pro';
  @tracked wifi = true;
  @tracked airplane = false;
  @tracked brightness = 40;
  @tracked rating = 6;
  @tracked price: Price = { lower: 100, upper: 350 };
  @tracked fruit = 'mango';
  @tracked color: string | undefined;
  @tracked size = 'm';
  @tracked country: string | undefined;
  @tracked extras: string[] = ['wifi'];
  @tracked view = 'list';
  @tracked tab = 'photos';

  toppingOptions = TOPPINGS;

  get toppingsText(): string {
    return this.toppings.join(', ');
  }

  get extrasText(): string {
    return this.extras.join(', ');
  }

  get allToppings(): boolean {
    return this.toppings.length === TOPPINGS.length;
  }

  get someToppings(): boolean {
    return this.toppings.length > 0 && !this.allToppings;
  }

  setAll = (checked: boolean) => (this.toppings = checked ? [...TOPPINGS] : []);
  setTopping = (name: string, checked: boolean) => {
    const rest = this.toppings.filter((t) => t !== name);
    this.toppings = checked
      ? TOPPINGS.filter((t) => t === name || rest.includes(t))
      : rest;
  };
  has = (name: string) => this.toppings.includes(name);

  setPlan = (value: string) => (this.plan = value);
  setWifi = (checked: boolean) => (this.wifi = checked);
  setAirplane = (checked: boolean) => (this.airplane = checked);
  setBrightness = (value: number | Price) =>
    (this.brightness = value as number);
  setRating = (value: number | Price) => (this.rating = value as number);
  setPrice = (value: number | Price) => (this.price = value as Price);
  dollars = (value: number) => `$${value}`;
  setFruit = (value: string) => (this.fruit = value);
  setColor = (value: string) => (this.color = value);
  setSize = (value: string) => (this.size = value);
  setCountry = (value: string) => (this.country = value);
  setExtras = (value: string[]) => (this.extras = value);
  setView = (value: string | number | undefined) => (this.view = String(value));
  setTab = (value: string | number | undefined) => (this.tab = String(value));

  sheetOptions = { header: 'Size', subHeader: 'Applies to every item' };
  modalOptions = { header: 'Country' };

  <template>
    <div class="demo-section"><h2>IonCheckbox</h2></div>
    <IonList>
      <IonItem>
        <IonCheckbox
          @checked={{this.allToppings}}
          @indeterminate={{this.someToppings}}
          @onUpdate={{this.setAll}}
        >All toppings</IonCheckbox>
      </IonItem>
      {{#each this.toppingOptions as |topping|}}
        <IonItem>
          <IonCheckbox
            @checked={{this.has topping}}
            @onUpdate={{fn this.setTopping topping}}
          >{{topping}}</IonCheckbox>
        </IonItem>
      {{/each}}
      <IonItem>
        <IonCheckbox
          @labelPlacement="end"
          @justify="start"
          @disabled={{true}}
          @checked={{true}}
        >
          Disabled, label at the end
        </IonCheckbox>
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="toppings">toppings: [{{this.toppingsText}}]</p>
    </div>

    <div class="demo-section"><h2>IonRadioGroup</h2></div>
    <IonList>
      <IonRadioGroup @value={{this.plan}} @onUpdate={{this.setPlan}}>
        <IonItem><IonRadio @value="free">Free</IonRadio></IonItem>
        <IonItem><IonRadio @value="pro">Pro</IonRadio></IonItem>
        <IonItem><IonRadio @value="team">Team</IonRadio></IonItem>
        <IonItem><IonRadio @value="legacy" @disabled={{true}}>Legacy (disabled)</IonRadio></IonItem>
      </IonRadioGroup>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="plan">plan: "{{this.plan}}"</p>
    </div>

    <div class="demo-section"><h2>IonToggle</h2></div>
    <IonList>
      <IonItem><IonToggle
          @checked={{this.wifi}}
          @onUpdate={{this.setWifi}}
        >Wi-Fi</IonToggle></IonItem>
      <IonItem>
        <IonToggle
          color="success"
          @enableOnOffLabels={{true}}
          @checked={{this.airplane}}
          @onUpdate={{this.setAirplane}}
          @helperText="On/off labels, success color"
        >Airplane mode</IonToggle>
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="toggles">wifi:
        {{this.wifi}}
        · airplane:
        {{this.airplane}}</p>
    </div>

    <div class="demo-section"><h2>IonRange</h2></div>
    <IonList>
      <IonItem>
        <IonRange
          id="brightness-range"
          aria-label="Brightness"
          @value={{this.brightness}}
          @onUpdate={{this.setBrightness}}
        >
          <IonIcon slot="start" @icon={{sunnyOutline}} aria-hidden="true" />
          <IonIcon slot="end" @icon={{sunny}} aria-hidden="true" />
        </IonRange>
      </IonItem>
      <IonItem>
        <IonRange
          id="rating-range"
          label="Rating"
          @labelPlacement="stacked"
          @min={{0}}
          @max={{10}}
          @pin={{true}}
          @snaps={{true}}
          @ticks={{true}}
          @value={{this.rating}}
          @onUpdate={{this.setRating}}
        />
      </IonItem>
      <IonItem>
        <IonRange
          id="price-range"
          label="Price"
          @labelPlacement="stacked"
          @dualKnobs={{true}}
          @min={{0}}
          @max={{500}}
          @step={{10}}
          @pin={{true}}
          @pinFormatter={{this.dollars}}
          @value={{this.price}}
          @onUpdate={{this.setPrice}}
        />
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="range">
        brightness:
        {{this.brightness}}
        · rating:
        {{this.rating}}
        · price: ${{this.price.lower}}–${{this.price.upper}}
      </p>
    </div>

    <div class="demo-section"><h2>IonSelect</h2></div>
    <IonList>
      <IonItem>
        <IonSelect
          id="select-alert"
          label="Alert"
          @value={{this.fruit}}
          @onUpdate={{this.setFruit}}
        >
          <IonSelectOption @value="apple">Apple</IonSelectOption>
          <IonSelectOption @value="mango">Mango</IonSelectOption>
          <IonSelectOption @value="pear">Pear</IonSelectOption>
        </IonSelect>
      </IonItem>
      <IonItem>
        <IonSelect
          id="select-sheet"
          label="Action sheet"
          interface="action-sheet"
          @interfaceOptions={{this.sheetOptions}}
          @value={{this.size}}
          @onUpdate={{this.setSize}}
        >
          <IonSelectOption @value="s">Small</IonSelectOption>
          <IonSelectOption @value="m">Medium</IonSelectOption>
          <IonSelectOption @value="l">Large</IonSelectOption>
        </IonSelect>
      </IonItem>
      <IonItem>
        <IonSelect
          id="select-popover"
          label="Popover"
          interface="popover"
          placeholder="Pick a color"
          @value={{this.color}}
          @onUpdate={{this.setColor}}
        >
          <IonSelectOption @value="red">Red</IonSelectOption>
          <IonSelectOption @value="green">Green</IonSelectOption>
          <IonSelectOption @value="blue">Blue</IonSelectOption>
        </IonSelect>
      </IonItem>
      <IonItem>
        <IonSelect
          id="select-modal"
          label="Modal"
          interface="modal"
          placeholder="Pick a country"
          @interfaceOptions={{this.modalOptions}}
          @value={{this.country}}
          @onUpdate={{this.setCountry}}
        >
          <IonSelectOption @value="ar">Argentina</IonSelectOption>
          <IonSelectOption @value="br">Brazil</IonSelectOption>
          <IonSelectOption @value="ca">Canada</IonSelectOption>
          <IonSelectOption @value="mx">Mexico</IonSelectOption>
          <IonSelectOption @value="es">Spain</IonSelectOption>
        </IonSelect>
      </IonItem>
      <IonItem>
        <IonSelect
          id="select-multiple"
          label="Multiple"
          placeholder="None"
          @multiple={{true}}
          @value={{this.extras}}
          @onUpdate={{this.setExtras}}
        >
          <IonSelectOption @value="wifi">Wi-Fi</IonSelectOption>
          <IonSelectOption @value="parking">Parking</IonSelectOption>
          <IonSelectOption @value="pool">Pool</IonSelectOption>
          <IonSelectOption @value="gym">Gym</IonSelectOption>
        </IonSelect>
      </IonItem>
    </IonList>
    <div class="demo-section">
      <p class="demo-value" data-value="select">
        fruit: "{{this.fruit}}" · size: "{{this.size}}" · color: "{{this.color}}"
        · country: "{{this.country}}" · extras: [{{this.extrasText}}]
      </p>

      <h2>IonSegment</h2>
      <IonSegment
        id="segment-view-mode"
        @value={{this.view}}
        @onUpdate={{this.setView}}
      >
        <IonSegmentButton @value="list"><IonIcon
            @icon={{list}}
            aria-hidden="true"
          /><IonLabel>List</IonLabel></IonSegmentButton>
        <IonSegmentButton @value="grid"><IonIcon
            @icon={{grid}}
            aria-hidden="true"
          /><IonLabel>Grid</IonLabel></IonSegmentButton>
      </IonSegment>
      <p class="demo-value" data-value="segment">view: "{{this.view}}"</p>

      <h2>IonSegmentView</h2>
      <IonSegment
        id="segment-tabs"
        @value={{this.tab}}
        @onUpdate={{this.setTab}}
      >
        <IonSegmentButton @value="photos" @contentId="seg-photos"><IonLabel
          >Photos</IonLabel></IonSegmentButton>
        <IonSegmentButton @value="albums" @contentId="seg-albums"><IonLabel
          >Albums</IonLabel></IonSegmentButton>
        <IonSegmentButton @value="shared" @contentId="seg-shared"><IonLabel
          >Shared</IonLabel></IonSegmentButton>
      </IonSegment>
      <IonSegmentView class="segment-view-box">
        <IonSegmentContent id="seg-photos">1,204 photos. Swipe sideways or tap a
          segment.</IonSegmentContent>
        <IonSegmentContent id="seg-albums">12 albums.</IonSegmentContent>
        <IonSegmentContent id="seg-shared">3 shared albums.</IonSegmentContent>
      </IonSegmentView>
      <p class="demo-value" data-value="segment-view">tab: "{{this.tab}}"</p>
    </div>
  </template>
}
