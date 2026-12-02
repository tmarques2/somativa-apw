# front

This template should help get you started developing with Vue 3 in Vite.

## Recommended IDE Setup

[VS Code](https://code.visualstudio.com/) + [Vue (Official)](https://marketplace.visualstudio.com/items?itemName=Vue.volar) (and disable Vetur).

## Recommended Browser Setup

- Chromium-based browsers (Chrome, Edge, Brave, etc.):
  - [Vue.js devtools](https://chromewebstore.google.com/detail/vuejs-devtools/nhdogjmejiglipccpnnnanhbledajbpd)
  - [Turn on Custom Object Formatter in Chrome DevTools](http://bit.ly/object-formatters)
- Firefox:
  - [Vue.js devtools](https://addons.mozilla.org/en-US/firefox/addon/vue-js-devtools/)
  - [Turn on Custom Object Formatter in Firefox DevTools](https://fxdx.dev/firefox-devtools-custom-object-formatters/)

## Customize configuration

See [Vite Configuration Reference](https://vite.dev/config/).

## Project Setup

```sh
npm ci
```

### Compile and Hot-Reload for Development

```sh
npm run dev
```

### Compile and Minify for Production

```sh
npm run build
```

### Unit Tests

Run the frontend unit tests once:

```sh
npm test
```

Run them in watch mode while developing:

```sh
npm run test:watch
```

The frontend uses `https://backend-somativa-apw-production.up.railway.app/api/` by default. Override it with `VITE_API_BASE_URL` when using a local or alternate backend.

### End-to-end Tests

Install the Playwright browser once and run the account/catalog/favorites flow:

```sh
npx playwright install chromium
npm run test:e2e
```

### Backend Unit Tests

Run the backend tests from this folder:

```powershell
cd ..\backend-somativa-apw
.\venv\Scripts\python.exe manage.py test filmes
```
