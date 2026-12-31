#!/bin/sh
# Bootstrap Drupal for the Backlit demo.
# Patches settings, installs Drupal, requires backlit via Composer,
# downloads the binary, configures components, creates demo content.
# Runs before php-fpm starts. Idempotent.

SETTINGS="/var/www/html/web/sites/default/settings.php"
EXTRA="/var/www/html/config/extra.settings.php"
EXTRA_DEST="/var/www/html/web/sites/default/extra.settings.php"
MARKER="extra.settings.php"
DRUSH="/var/www/html/vendor/bin/drush"
COMPOSER="/usr/local/bin/composer"
COMPONENTS_SRC="/var/www/html/config/components"
COMPONENTS_DEST="/var/www/html/web/modules/custom/backlit_demo_components/js"

# Wait for Drupal files to be copied (wodby does this on first boot)
for i in $(seq 1 30); do
  [ -f "$SETTINGS" ] && break
  sleep 1
done

if [ ! -f "$SETTINGS" ]; then
  echo "init.sh: settings.php not found after 30s, skipping"
  exit 0
fi

# Copy extra settings into sites/default/
cp "$EXTRA" "$EXTRA_DEST" 2>/dev/null

# Append include if not already present
if ! grep -q "$MARKER" "$SETTINGS"; then
  printf '\ninclude $app_root . "/" . $site_path . "/extra.settings.php";\n' >> "$SETTINGS"
fi

# Wait for MariaDB to be ready
echo "init.sh: waiting for database..."
for i in $(seq 1 60); do
  if php -r "new PDO('mysql:host=${DB_HOST};port=${DB_PORT}', '${DB_USER}', '${DB_PASSWORD}');" 2>/dev/null; then
    break
  fi
  sleep 2
done

# Install Drupal if not already installed
if ! $DRUSH status --field=bootstrap 2>/dev/null | grep -q "Successful"; then
  echo "init.sh: installing Drupal..."
  $DRUSH site:install standard \
    --db-url="mysql://${DB_USER}:${DB_PASSWORD}@${DB_HOST}:${DB_PORT}/${DB_NAME}" \
    --site-name="Backlit Demo" \
    --account-name=admin \
    --account-pass=admin \
    --yes

  # The image's entrypoint can leave typed-config discovery caches stale
  # after site:install, which makes config-entity saves fail silently
  # (node types and their displays end up missing). Rebuild caches, then
  # repair-import the standard profile's node configuration if absent.
  $DRUSH cr
  php /var/www/html/config/repair-standard-config.php 2>&1 | grep "^repair" || true

  # Allow raw HTML in Full HTML format
  $DRUSH config:set filter.format.full_html filters.filter_html status false --yes 2>/dev/null
  $DRUSH config:set filter.format.full_html filters.filter_htmlcorrector status false --yes 2>/dev/null

  # Install Backlit via Composer
  echo "init.sh: installing Backlit..."
  cd /var/www/html
  $COMPOSER require bennypowers/backlit --no-interaction 2>&1 || true

  # Download the runtime binary
  echo "init.sh: downloading runtime binary..."
  BACKLIT_DIR="/var/www/html/web/modules/contrib/backlit"
  # No version argument: use the script's default, which tracks the
  # latest lit-ssr release (v0.6.0 as of this change).
  cd "$BACKLIT_DIR" && sh scripts/download-binary.sh 2>&1 || true
  cd /var/www/html

  # Copy demo component JS files where Backlit can find them
  echo "init.sh: setting up demo components (pre-bundled)..."
  mkdir -p "$COMPONENTS_DEST"
  cp "$COMPONENTS_SRC"/../dist/backlit-demo-components.js "$COMPONENTS_DEST/"

  # Configure Backlit to use the pre-built bundle: the container has no
  # Node.js, so components_dir mode (esbuild at startup) cannot resolve
  # npm dependencies there.
  cat >> "$EXTRA_DEST" << 'PHPSETTINGS'

$settings['backlit']['bundle'] = '/var/www/html/web/modules/custom/backlit_demo_components/backlit-demo-components.js';
PHPSETTINGS

  # Enable the module
  $DRUSH en backlit --yes

  # Disable caching for dev
  $DRUSH state:set system.performance css.preprocess 0 --input-format=integer --yes
  $DRUSH state:set system.performance js.preprocess 0 --input-format=integer --yes

  # Create demo content
  $DRUSH php:eval '
    use Drupal\node\Entity\Node;
    $node = Node::create([
      "type" => "page",
      "title" => "Backlit Demo",
      "body" => [
        "value" => "<h2>Ambitious Site Builder Status</h2>\n\n<my-alert type=\"success\">Drush site:install complete. The drop is always moving.</my-alert>\n<my-alert type=\"info\">Backlit is handling your shadow DOM. No JavaScript was harmed in the rendering of this page.</my-alert>\n<my-alert type=\"error\">Warning: attempting to use inline templates without Twig will summon Dries.</my-alert>\n\n<x-card>\n  <h2 slot=\"header\">Module Status</h2>\n  <p>backlit <x-badge state=\"success\">enabled</x-badge></p>\n  <p>node.js_sidecar <x-badge state=\"danger\">deprecated</x-badge></p>\n  <p>declarative_shadow_dom <x-badge state=\"info\">it just works</x-badge></p>\n</x-card>\n\n<x-card>\n  <h2 slot=\"header\">How This Page Was Rendered</h2>\n  <p>Every web component on this page was server-rendered by a WASM module running inside a Go binary. Drupal piped the HTML through stdin, got Declarative Shadow DOM back on stdout. No Node.js container. No HTTP sidecar. Just vibes and NUL bytes.</p>\n  <p><em>Disable JavaScript in your browser. The components still render. That is the way of the Lit.</em></p>\n</x-card>",
        "format" => "full_html",
      ],
      "status" => 1,
    ]);
    $node->save();
    echo "Created node/" . $node->id() . "\n";
  '

  # Set demo page as front page
  $DRUSH config:set system.site page.front /node/1 --yes

  $DRUSH cr

  echo "init.sh: Drupal installed and configured"
else
  echo "init.sh: Drupal already installed"
fi
