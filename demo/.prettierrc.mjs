export default {
  plugins: ['prettier-plugin-ember-template-tag'],
  printWidth: 120,
  overrides: [
    {
      files: '*.{js,gjs,ts,gts,mjs,mts,cjs,cts,vue}',
      options: {
        singleQuote: true,
        templateSingleQuote: false,
      },
    },
  ],
};
