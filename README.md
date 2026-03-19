# Backlit Demo

A working demo of [Backlit](https://github.com/bennypowers/backlit) -- server-rendered Lit web components in Drupal, no Node.js required.

Companion repo to the blog post [Introducing Backlit: Lit SSR for Drupal, Hold the Node](https://bennypowers.dev/posts/drupal-lit-ssr-wasm/).

## Quick start

```sh
git clone https://github.com/bennypowers/drupal-lit-ssr-wasm
cd drupal-lit-ssr-wasm
podman compose up
```

The first boot takes a few minutes -- Drupal auto-installs via Drush, pulls Backlit from Packagist, downloads the runtime binary, copies component JS files into place, creates demo content, and sets the front page. Browse to http://localhost:8888 when it's done.

Disable JavaScript in your browser. The components still render. That is the way of the Lit.

**Login**: admin / admin

## Component JS files

Backlit needs plain JavaScript component definitions to know what to render. This demo provides three in `config/components/`:

- `my-alert.js` -- alert banner (success/error/info)
- `x-card.js` -- card with header/body/footer slots
- `x-badge.js` -- status badge

These are standard LitElement classes using the globals that Backlit's WASM engine provides (`LitElement`, `html`, `css`, etc.) -- no import statements needed.

To add your own components: drop `.js` files in `config/components/` and restart.

## What happens on first boot

The init script (`config/init.sh`) does everything automatically:

1. Waits for MariaDB to be ready
2. Installs Drupal 11 (standard profile)
3. Patches settings to trust `localhost`
4. `composer require bennypowers/backlit`
5. Downloads the `lit-ssr-runtime` binary
6. Copies component JS from `config/components/` into Drupal
7. Configures `$settings['backlit']['components_dir']`
8. `drush en backlit`
9. Creates a demo page with web components
10. Sets it as the front page

## See also

- [Backlit](https://github.com/bennypowers/backlit) -- the Drupal module
- [lit-ssr-wasm](https://github.com/bennypowers/lit-ssr-wasm) -- the WASM engine, Go library, and browser demo
- [Blog post](https://bennypowers.dev/posts/drupal-lit-ssr-wasm/)
