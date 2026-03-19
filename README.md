# Backlit Demo

A working demo of [Backlit](https://github.com/bennypowers/backlit) -- server-rendered Lit web components in Drupal, no Node.js required.

Companion repo to the blog post [Introducing Backlit: Lit SSR for Drupal, Hold the Node](https://bennypowers.dev/posts/drupal-lit-ssr-wasm/).

## Quick start

```sh
git clone https://github.com/bennypowers/drupal-lit-ssr-wasm
cd drupal-lit-ssr-wasm
podman compose up
```

The first boot takes a few minutes -- Drupal auto-installs via Drush, pulls Backlit from Packagist, downloads the lit-ssr binary, creates demo content, and sets the front page. Browse to http://localhost:8888 when it's done.

Disable JavaScript in your browser. The components still render. That is the way of the Lit.

**Login**: admin / admin

## What happens on first boot

The init script (`config/init.sh`) does everything automatically:

1. Waits for MariaDB to be ready
2. Installs Drupal 11 (standard profile)
3. Patches settings to trust `localhost`
4. `composer require bennypowers/backlit` (downloads the binary)
5. `drush en backlit`
6. Disables HTML tag filtering for Full HTML
7. Creates a demo page with web components
8. Sets it as the front page

## See also

- [Backlit](https://github.com/bennypowers/backlit) -- the Drupal module
- [lit-ssr-wasm](https://github.com/bennypowers/lit-ssr-wasm) -- the WASM engine, Go library, and browser demo
- [Blog post](https://bennypowers.dev/posts/drupal-lit-ssr-wasm/)
