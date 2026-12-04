import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonBackButton,
  IonFooter,
  IonContent,
  IonIcon,
  IonSearchbar,
  IonSegment,
  IonSegmentButton,
  IonLabel,
  IonList,
  IonItem,
  IonModal,
  IonText,
} from 'ionic-ember';
import {
  create,
  ellipsisHorizontal,
  ellipsisVertical,
  personCircleOutline,
  search,
  shareOutline,
  trashOutline,
} from 'ionicons/icons';

const FRUITS = [
  'Apple',
  'Banana',
  'Cherry',
  'Grape',
  'Mango',
  'Orange',
  'Peach',
  'Pear',
];

const COLORS = [
  'primary',
  'secondary',
  'tertiary',
  'success',
  'warning',
  'danger',
  'dark',
  'medium',
  'light',
];

export default class ToolbarsDemo extends Component {
  @tracked query = '';
  @tracked filter = 'all';
  @tracked pageOpen = false;

  setQuery = (value: string | null | undefined) => (this.query = value ?? '');
  setFilter = (value: string | number | undefined) =>
    (this.filter = String(value));

  get results(): string[] {
    const query = this.query.trim().toLowerCase();
    return FRUITS.filter((fruit) => fruit.toLowerCase().includes(query));
  }

  get filtered(): string[] {
    return this.filter === 'all'
      ? FRUITS
      : FRUITS.filter((_, i) => i % 2 === 0);
  }

  openPage = () => (this.pageOpen = true);
  closePage = () => (this.pageOpen = false);

  <template>
    {{! Collapsible large title: on iOS it shrinks into the page's own header (templates/tabs/component.gts) as you scroll. }}
    <IonHeader @collapse="condense">
      <IonToolbar>
        <IonTitle size="large">Toolbars</IonTitle>
      </IonToolbar>
    </IonHeader>

    <div class="demo-section">
      <h2>Buttons and back button</h2>
    </div>
    <IonToolbar>
      <IonButtons slot="start">
        <IonBackButton @defaultHref="/components" text="Components" />
      </IonButtons>
      <IonTitle>Title</IonTitle>
      <IonButtons slot="end">
        <IonButton aria-label="Profile"><IonIcon
            slot="icon-only"
            @icon={{personCircleOutline}}
          /></IonButton>
      </IonButtons>
    </IonToolbar>
    <IonToolbar>
      <IonButtons slot="secondary">
        <IonButton aria-label="Search"><IonIcon
            slot="icon-only"
            @icon={{search}}
          /></IonButton>
      </IonButtons>
      <IonTitle>Slots</IonTitle>
      <IonButtons slot="primary">
        <IonButton aria-label="More"><IonIcon
            slot="icon-only"
            @ios={{ellipsisHorizontal}}
            @md={{ellipsisVertical}}
          /></IonButton>
      </IonButtons>
    </IonToolbar>

    <div class="demo-section">
      <h2>Colors</h2>
    </div>
    <div class="demo-stack">
      {{#each COLORS as |color|}}
        <IonToolbar color={{color}}>
          <IonTitle>{{color}}</IonTitle>
          <IonButtons slot="end">
            <IonButton aria-label="Edit"><IonIcon
                slot="icon-only"
                @icon={{create}}
              /></IonButton>
          </IonButtons>
        </IonToolbar>
      {{/each}}
    </div>

    <div class="demo-section">
      <h2>Searchbar in a toolbar</h2>
    </div>
    <IonToolbar>
      <IonSearchbar
        id="toolbar-search"
        placeholder="Filter fruits"
        @value={{this.query}}
        @onUpdate={{this.setQuery}}
      />
    </IonToolbar>
    <div class="demo-section">
      <span
        class="demo-value"
        id="toolbar-search-results"
      >{{this.results.length}}
        found:
        {{#each this.results as |fruit index|}}{{if
            index
            ", "
          }}{{fruit}}{{/each}}</span>

      <h2>Segment in a toolbar</h2>
    </div>
    <IonToolbar>
      <IonSegment
        id="toolbar-segment"
        @value={{this.filter}}
        @onUpdate={{this.setFilter}}
      >
        <IonSegmentButton value="all"><IonLabel
          >All</IonLabel></IonSegmentButton>
        <IonSegmentButton value="favorites"><IonLabel
          >Favorites</IonLabel></IonSegmentButton>
      </IonSegment>
    </IonToolbar>
    <div class="demo-section">
      <span class="demo-value" id="toolbar-segment-value">{{this.filter}}:
        {{this.filtered.length}}
        fruits</span>

      <h2>Header, content and footer</h2>
      <div class="demo-screen">
        <div class="ion-page">
          <IonHeader>
            <IonToolbar>
              <IonTitle>Inbox</IonTitle>
            </IonToolbar>
          </IonHeader>
          <IonContent class="ion-padding">
            <p>The content scrolls between a fixed header and footer.</p>
            {{#each FRUITS as |fruit|}}<p>{{fruit}}</p>{{/each}}
          </IonContent>
          <IonFooter>
            <IonToolbar>
              <IonButtons slot="start">
                <IonButton aria-label="Delete"><IonIcon
                    slot="icon-only"
                    @icon={{trashOutline}}
                  /></IonButton>
              </IonButtons>
              <IonTitle size="small">Updated just now</IonTitle>
              <IonButtons slot="end">
                <IonButton aria-label="Share"><IonIcon
                    slot="icon-only"
                    @icon={{shareOutline}}
                  /></IonButton>
              </IonButtons>
            </IonToolbar>
          </IonFooter>
        </div>
      </div>

      <h2>Translucent header and footer</h2>
      <IonText color="medium"><p class="demo-note">A full page in a modal:
          <code>@translucent</code>
          bars over a
          <code>@fullscreen</code>
          content, with a large title and a searchbar that collapse on iOS.</p></IonText>
      <IonButton
        expand="block"
        id="open-translucent"
        @onClick={{this.openPage}}
      >Open the page</IonButton>
    </div>

    <IonModal @isOpen={{this.pageOpen}} @onDidDismiss={{this.closePage}}>
      <IonHeader @translucent={{true}}>
        <IonToolbar>
          <IonButtons slot="start">
            <IonButton
              id="close-translucent"
              @onClick={{this.closePage}}
            >Close</IonButton>
          </IonButtons>
          <IonTitle>Library</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent @fullscreen={{true}}>
        <IonHeader @collapse="condense">
          <IonToolbar>
            <IonTitle size="large">Library</IonTitle>
          </IonToolbar>
          <IonToolbar>
            <IonSearchbar placeholder="Search" />
          </IonToolbar>
        </IonHeader>
        <IonList>
          {{#each COLORS as |color|}}
            {{#each FRUITS as |fruit|}}
              <IonItem>
                <div slot="start" class="demo-swatch ion-color-{{color}}"></div>
                <IonLabel>{{fruit}} · {{color}}</IonLabel>
              </IonItem>
            {{/each}}
          {{/each}}
        </IonList>
      </IonContent>
      <IonFooter @translucent={{true}}>
        <IonToolbar>
          <IonTitle size="small">{{FRUITS.length}} fruits in 9 colors</IonTitle>
        </IonToolbar>
      </IonFooter>
    </IonModal>
  </template>
}
