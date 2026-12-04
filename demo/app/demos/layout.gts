import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import {
  IonGrid,
  IonRow,
  IonCol,
  IonText,
  IonAccordionGroup,
  IonAccordion,
  IonItem,
  IonLabel,
  IonBreadcrumbs,
  IonBreadcrumb,
  IonButton,
  IonImg,
  IonIcon,
  IonToggle,
} from 'ionic-ember';
import {
  logoApple,
  logoAndroid,
  heart,
  heartOutline,
  heartSharp,
  star,
  homeOutline,
  folderOutline,
  documentTextOutline,
} from 'ionicons/icons';

/** A landscape drawn inline: the demo loads nothing from other hosts. */
const LANDSCAPE = `data:image/svg+xml,${encodeURIComponent(
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 160">
    <rect width="320" height="160" fill="#8ec5fc"/>
    <circle cx="250" cy="42" r="22" fill="#ffd166"/>
    <path d="M0 160 L90 60 L150 120 L210 70 L320 160 Z" fill="#3a7d44"/>
    <path d="M0 160 L60 110 L130 160 Z" fill="#2d6a4f"/>
  </svg>`,
)}`;

function isCollapsedIndicator(target: EventTarget): boolean {
  return (
    target instanceof Element &&
    target.classList.contains('breadcrumbs-collapsed-indicator')
  );
}

const PATH = [
  'Home',
  'Documents',
  'Projects',
  'ionic-ember',
  'docs',
  'layout.md',
];

export default class LayoutDemo extends Component {
  @tracked openSections: string[] = ['grid'];
  @tracked readonly = false;
  @tracked disabled = false;
  @tracked path = PATH;
  @tracked maxItems: number | undefined = 4;
  @tracked imageLoaded = false;
  @tracked showIonImg = false;

  /** `@onUpdate` only hears the group's own ionChange, not one bubbling up from an input inside an accordion. */
  setSections = (value: string | string[] | null | undefined) =>
    (this.openSections = Array.isArray(value) ? value : value ? [value] : []);

  get openList(): string {
    return this.openSections.length ? this.openSections.join(', ') : 'none';
  }

  setReadonly = (value: boolean) => (this.readonly = value);
  setDisabled = (value: boolean) => (this.disabled = value);

  goTo = (index: number, event: Event) => {
    // The ellipsis is a button inside a breadcrumb: its click reaches the breadcrumb too.
    if (event.composedPath().some(isCollapsedIndicator)) return;
    this.path = this.path.slice(0, index + 1);
  };
  expand = () => (this.maxItems = undefined);
  reset = () => {
    this.path = PATH;
    this.maxItems = 4;
  };

  imageDidLoad = () => (this.imageLoaded = true);
  setShowIonImg = (value: boolean) => (this.showIonImg = value);

  <template>
    <div class="demo-section">
      <h2>IonGrid: responsive columns</h2>
      <IonText color="medium"><p class="demo-note">12 columns.
          <code>size</code>
          applies at every width,
          <code>size-md</code>
          from 768px up: widen the window to see the cells reflow.</p></IonText>
    </div>
    <IonGrid class="demo-grid">
      <IonRow>
        <IonCol size="12" size-md="4">12 · md 4</IonCol>
        <IonCol size="6" size-md="4">6 · md 4</IonCol>
        <IonCol size="6" size-md="4">6 · md 4</IonCol>
      </IonRow>
      <IonRow>
        <IonCol>auto</IonCol>
        <IonCol>auto</IonCol>
        <IonCol size="6">6</IonCol>
      </IonRow>
      <IonRow>
        <IonCol size="4" offset="4">4 · offset 4</IonCol>
      </IonRow>
      <IonRow>
        <IonCol size="6" offset="3" size-md="3" offset-md="0">6 · offset 3 · md
          3 · md offset 0</IonCol>
      </IonRow>
      <IonRow class="ion-align-items-center">
        <IonCol size="4"><div class="demo-tall">tall</div></IonCol>
        <IonCol size="4">centered</IonCol>
        <IonCol size="4" class="ion-align-self-end">self end</IonCol>
      </IonRow>
    </IonGrid>

    <div class="demo-section">
      <h2>IonText</h2>
      <p>
        <IonText color="primary">primary</IonText>
        ·
        <IonText color="secondary">secondary</IonText>
        ·
        <IonText color="success">success</IonText>
        ·
        <IonText color="warning">warning</IonText>
        ·
        <IonText color="danger">danger</IonText>
        ·
        <IonText color="medium">medium</IonText>
      </p>
      <IonText color="tertiary"><h3>A tertiary heading</h3></IonText>

      <h2>IonAccordionGroup</h2>
      <span class="demo-value" id="accordion-value">open:
        {{this.openList}}</span>
    </div>
    <IonAccordionGroup
      @multiple={{true}}
      @value={{this.openSections}}
      @readonly={{this.readonly}}
      @disabled={{this.disabled}}
      @onUpdate={{this.setSections}}
    >
      <IonAccordion @value="grid">
        <IonItem slot="header"><IonLabel>Grid</IonLabel></IonItem>
        <div class="ion-padding" slot="content">IonGrid, IonRow and IonCol: a
          flexbox grid of 12 columns.</div>
      </IonAccordion>
      <IonAccordion @value="text">
        <IonItem slot="header"><IonLabel>Text</IonLabel></IonItem>
        <div class="ion-padding" slot="content">IonText colors whatever it
          wraps.</div>
      </IonAccordion>
      <IonAccordion @value="locked" @disabled={{true}}>
        <IonItem slot="header"><IonLabel>Always disabled</IonLabel></IonItem>
        <div class="ion-padding" slot="content">Never shown.</div>
      </IonAccordion>
    </IonAccordionGroup>
    <IonItem lines="none">
      <IonToggle
        id="accordion-readonly"
        @checked={{this.readonly}}
        @onUpdate={{this.setReadonly}}
      >Group readonly</IonToggle>
    </IonItem>
    <IonItem lines="none">
      <IonToggle
        id="accordion-disabled"
        @checked={{this.disabled}}
        @onUpdate={{this.setDisabled}}
      >Group disabled</IonToggle>
    </IonItem>

    <div class="demo-section">
      <h2>IonBreadcrumbs</h2>
      <IonText color="medium"><p class="demo-note">
          <code>@maxItems=4</code>: tap the ellipsis to expand them all, a crumb
          to go up.</p></IonText>
    </div>
    <IonBreadcrumbs
      @maxItems={{this.maxItems}}
      @itemsBeforeCollapse={{1}}
      @itemsAfterCollapse={{2}}
      @onIonCollapsedClick={{this.expand}}
    >
      {{#each this.path as |name index|}}
        <IonBreadcrumb {{on "click" (fn this.goTo index)}}>
          {{#if index}}
            <IonIcon slot="start" @icon={{folderOutline}} />
          {{else}}
            <IonIcon slot="start" @icon={{homeOutline}} />
          {{/if}}
          {{name}}
        </IonBreadcrumb>
      {{/each}}
    </IonBreadcrumbs>
    <div class="demo-section">
      <div class="demo-row">
        <span class="demo-value" id="crumb-count">{{this.path.length}}
          crumbs</span>
        <IonButton
          @size="small"
          fill="clear"
          @onClick={{this.reset}}
        >Reset</IonButton>
      </div>

      <h2>IonImg</h2>
      <IonText color="medium"><p class="demo-note">Deprecated in Ionic 9 (core
          logs a warning when one renders): a native
          <code>&lt;img loading="lazy"&gt;</code>
          does the same.</p></IonText>
      <div class="demo-img">
        <img
          src={{LANDSCAPE}}
          alt="Green hills under a yellow sun"
          loading="lazy"
        />
      </div>
    </div>
    <IonItem lines="none">
      <IonToggle
        id="show-ion-img"
        @checked={{this.showIonImg}}
        @onUpdate={{this.setShowIonImg}}
      >Render the IonImg</IonToggle>
    </IonItem>
    <div class="demo-section">
      {{#if this.showIonImg}}
        <div class="demo-img">
          <IonImg
            @src={{LANDSCAPE}}
            @alt="Green hills under a yellow sun"
            @onIonImgDidLoad={{this.imageDidLoad}}
          />
        </div>
        <span class="demo-value" id="img-status">{{if
            this.imageLoaded
            "ionImgDidLoad fired"
            "loading…"
          }}</span>
      {{/if}}

      <h2>IonIcon</h2>
      <div class="demo-row demo-icons">
        <IonIcon @icon={{heart}} aria-label="Heart" />
        <IonIcon @icon={{heartOutline}} aria-label="Heart outline" />
        <IonIcon @icon={{heartSharp}} aria-label="Heart sharp" />
        <IonIcon @ios={{logoApple}} @md={{logoAndroid}} aria-label="Platform" />
        <span class="demo-value">@ios / @md: Apple on iOS, Android on MD</span>
      </div>
      <div class="demo-row demo-icons">
        <IonIcon @icon={{star}} @color="primary" aria-hidden="true" />
        <IonIcon @icon={{star}} @color="success" aria-hidden="true" />
        <IonIcon @icon={{star}} @color="warning" aria-hidden="true" />
        <IonIcon @icon={{star}} @color="danger" aria-hidden="true" />
        <IonIcon @icon={{star}} @color="medium" aria-hidden="true" />
      </div>
      <div class="demo-row">
        <IonIcon
          @icon={{documentTextOutline}}
          @size="small"
          aria-hidden="true"
        />
        <IonIcon @icon={{documentTextOutline}} aria-hidden="true" />
        <IonIcon
          @icon={{documentTextOutline}}
          @size="large"
          aria-hidden="true"
        />
        <IonIcon
          @icon={{documentTextOutline}}
          style="font-size: 64px"
          aria-hidden="true"
        />
        <span class="demo-value">small · default · large · 64px</span>
      </div>
    </div>
  </template>
}
