import { defineConfig } from "vitepress";

const components = [
  ["buttons", "Buttons"],
  ["inputs", "Text inputs"],
  ["selection", "Selection"],
  ["datetime", "Date and pickers"],
  ["lists", "Lists"],
  ["cards", "Cards, chips and badges"],
  ["layout", "Layout and content"],
  ["progress", "Progress"],
  ["scrolling", "Scrolling"],
  ["toolbars", "Toolbars"],
  ["menu", "Menu"],
  ["nav", "IonNav"],
] as const;

// GitHub Pages serves the site from /<repo>/; the workflow sets SITE_BASE.
export default defineConfig({
  base: process.env.SITE_BASE ?? "/",
  title: "ionic-ember",
  description:
    "Ionic Framework for Ember: components, overlays and native-feeling stack navigation on the Ember router.",
  cleanUrls: true,
  lastUpdated: false,
  markdown: {
    // Inline code is full of Glimmer's `{{...}}`, which Vue would read as interpolation.
    config(md) {
      const inline = md.renderer.rules.code_inline!;
      md.renderer.rules.code_inline = (tokens, idx, options, env, self) =>
        inline(tokens, idx, options, env, self).replace(
          /^<code/,
          "<code v-pre",
        );
    },
  },
  themeConfig: {
    nav: [
      { text: "Guide", link: "/guide/getting-started" },
      { text: "Components", link: "/components/buttons" },
      { text: "Demo", link: "/demo" },
    ],
    sidebar: [
      {
        text: "Guide",
        items: [
          { text: "Getting started", link: "/guide/getting-started" },
          { text: "Components and binding", link: "/guide/components" },
          { text: "Navigation", link: "/guide/navigation" },
          { text: "Tabs", link: "/guide/tabs" },
          { text: "Page lifecycle", link: "/guide/lifecycle" },
          { text: "Overlays", link: "/guide/overlays" },
          { text: "Without an Ember app", link: "/guide/standalone" },
          { text: "Theming and platform", link: "/guide/theming" },
          {
            text: "Differences from React and Vue",
            link: "/guide/differences",
          },
        ],
      },
      {
        text: "Components",
        items: components.map(([name, text]) => ({
          text,
          link: `/components/${name}`,
        })),
      },
    ],
    search: { provider: "local" },
    outline: { level: [2, 3] },
    footer: {
      message:
        "Community project, not affiliated with or endorsed by Ionic. MIT license.",
    },
  },
});
