---
aside: false
---

<script setup>
import { withBase } from 'vitepress';
</script>

# Live demo

An Ember app built with ionic-ember, in iOS or Material mode. It is the same app that every page of these docs
embeds. <a :href="withBase('/app/')" target="_blank">Open it full screen</a> and try it on your phone too.

<DemoFrame path="/components" :height="780" />

What to try:

- **Components**: one page per component family. Each opens as a push onto the tab's stack.
- **Navigation**: pushes with `@routerLink` and `@route`, the `ion-router` service (`push`, `replace`,
  `navigateRoot`, `goBack`), a route whose model hook takes 1.2 s, relative links, and each page's lifecycle events.
  On iOS, swipe from the left edge to go back.
- **Overlays**: alert, action sheet, toast, loading, modal (full, sheet, card), popover, inline and from code.
- **Settings**: switch the mode and the palette.

Each tab keeps its own stack: push a few pages, switch tabs and come back. Tapping the active tab pops it to its root.

The demo's source is in [`demo/`](https://github.com/betocantu93/ionic-ember/tree/main/demo) of the repository.
