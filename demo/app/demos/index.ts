import type { ComponentLike } from "@glint/template";
import Buttons from "./buttons.gts";
import Inputs from "./inputs.gts";
import Selection from "./selection.gts";
import Datetime from "./datetime.gts";
import Lists from "./lists.gts";
import Cards from "./cards.gts";
import Layout from "./layout.gts";
import Progress from "./progress.gts";
import Scrolling from "./scrolling.gts";
import Toolbars from "./toolbars.gts";
import Menu from "./menu.gts";
import Nav from "./nav.gts";

export interface Demo {
  /** URL segment: `#/components/<name>`; the docs link to it. */
  name: string;
  title: string;
  /** The components it shows. */
  summary: string;
  component: ComponentLike;
}

export const demos: Demo[] = [
  {
    name: "buttons",
    title: "Buttons",
    summary:
      "IonButton, IonButtons, IonFab, IonFabButton, IonFabList, IonRippleEffect",
    component: Buttons,
  },
  {
    name: "inputs",
    title: "Text inputs",
    summary:
      "IonInput, IonInputPasswordToggle, IonTextarea, IonInputOtp, IonSearchbar",
    component: Inputs,
  },
  {
    name: "selection",
    title: "Selection",
    summary:
      "IonCheckbox, IonRadioGroup, IonRadio, IonToggle, IonRange, IonSelect, IonSegment",
    component: Selection,
  },
  {
    name: "datetime",
    title: "Date and pickers",
    summary: "IonDatetime, IonDatetimeButton, IonPicker, IonPickerColumn",
    component: Datetime,
  },
  {
    name: "lists",
    title: "Lists",
    summary:
      "IonList, IonItem, IonLabel, IonNote, IonItemSliding, IonItemDivider, IonReorderGroup",
    component: Lists,
  },
  {
    name: "cards",
    title: "Cards, chips and badges",
    summary:
      "IonCard, IonCardHeader, IonChip, IonBadge, IonAvatar, IonThumbnail",
    component: Cards,
  },
  {
    name: "layout",
    title: "Layout and content",
    summary:
      "IonGrid, IonRow, IonCol, IonText, IonAccordionGroup, IonBreadcrumbs, IonImg, IonIcon",
    component: Layout,
  },
  {
    name: "progress",
    title: "Progress",
    summary: "IonProgressBar, IonSpinner, IonSkeletonText",
    component: Progress,
  },
  {
    name: "scrolling",
    title: "Scrolling",
    summary: "IonRefresher, IonInfiniteScroll, IonContent scroll events",
    component: Scrolling,
  },
  {
    name: "toolbars",
    title: "Toolbars",
    summary:
      "IonHeader, IonToolbar, IonTitle, IonButtons, IonFooter, collapsible titles",
    component: Toolbars,
  },
  {
    name: "menu",
    title: "Menu",
    summary:
      "IonMenu, IonMenuButton, IonMenuToggle, IonSplitPane, menuController",
    component: Menu,
  },
  {
    name: "nav",
    title: "IonNav",
    summary: "IonNav, IonNavLink: a stack without the router, inside a modal",
    component: Nav,
  },
];

export function demoNamed(name: string): Demo | undefined {
  return demos.find((demo) => demo.name === name);
}
