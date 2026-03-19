# drupal-lit-ssr-wasm

Server-render [Lit](https://lit.dev) web components in [Drupal](https://www.drupal.org/) using a single Go binary -- no Node.js, no containers, no external services.

This is the companion repo to the blog post [Lit SSR for Drupal, Without Node.js](https://bennypowers.dev/posts/drupal-lit-ssr-wasm/).

## How it works

A Go CLI binary embeds a WASM module containing [QuickJS](https://bellard.org/quickjs/), the [Lit SSR engine](https://www.npmjs.com/package/@lit-labs/ssr), and your component definitions. Drupal's PHP calls the binary via `proc_open()`, writing HTML to stdin and reading Declarative Shadow DOM enhanced HTML from stdout.

The WASM instance stays warm across renders via a NUL-delimited read-loop protocol. After a one-time ~350ms cold start, each render takes about 0.32ms.

## Quick start

### 1. Download the binary

```sh
./scripts/download-binary.sh v0.0.1
```

This downloads the `lit-ssr` binary for your platform into the module's `bin/` directory. Supported platforms: linux-x64, linux-arm64, darwin-x64, darwin-arm64, win32-x64, win32-arm64.

### 2. Start Drupal

```sh
podman compose up
```

Browse to http://localhost:8000 and complete the Drupal installation wizard.

### 3. Configure Drupal

1. Visit Administration > Configuration > Content authoring > Text formats
2. In "Full HTML", uncheck "Limit allowed HTML tags and correct faulty HTML"
3. Visit Administration > Extend, enable "Lit SSR WASM"

### 4. Add web component content

Create a page with Full HTML containing web components:

```html
<my-alert type="success">Deployment complete</my-alert>
<my-alert type="error">Build failed</my-alert>
<my-alert type="info">Next deploy at 3:00 PM</my-alert>
```

View the page -- the components will be server-rendered with Declarative Shadow DOM. Disable JavaScript in dev tools to verify they still render.

## Building a custom WASM module

The default binary ships with example components. To use your own:

1. Clone [lit-ssr-wasm](https://github.com/bennypowers/lit-ssr-wasm)
2. Write your LitElement components in `src/components/`
3. Import them in `src/entry.ts`, add tag names to `KNOWN_ELEMENTS`
4. `npm run build`
5. Copy `dist/lit-ssr-builtin.wasm` to `go/lit-ssr.wasm`
6. Build: `cd go && make linux-x64` (or your target platform)
7. Copy the binary to this repo's `web/modules/custom/lit_ssr_wasm/bin/`

## Project structure

```
web/modules/custom/lit_ssr_wasm/
  lit_ssr_wasm.info.yml           # Module metadata
  lit_ssr_wasm.services.yml       # Service definitions
  bin/                            # Platform-specific binaries (gitignored)
    lit-ssr-linux-x64
    lit-ssr-darwin-arm64
    ...
  src/
    Service/
      LitSsrRenderer.php          # Process manager + NUL-delimited I/O
    EventSubscriber/
      SsrResponseSubscriber.php   # KernelEvents::RESPONSE hook
```

## See also

- [lit-ssr-wasm](https://github.com/bennypowers/lit-ssr-wasm) -- the WASM module, Go library, and browser demo
- [Blog post: Lit SSR for Drupal, Without Node.js](https://bennypowers.dev/posts/drupal-lit-ssr-wasm/)
- [Previous approach (2024): Node.js sidecar](https://bennypowers.dev/posts/drupal-lit-ssr/)
