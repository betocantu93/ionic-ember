import { defineConfig } from 'vite';
import { extensions, ember } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';

// The docs site serves the demo from a sub-path (`DEMO_BASE=/ionic-ember/demo/`); the app uses Ember's hash location,
// so a static host needs no rewrites.
export default defineConfig({
  base: process.env.DEMO_BASE ?? '/',
  plugins: [ember(), babel({ babelHelpers: 'inline', extensions })],
  server: { port: 4180 },
});
