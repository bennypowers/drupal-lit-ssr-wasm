<?php

/**
 * @file
 * Extra settings for the lit-ssr-wasm demo.
 * Mounted into the container and appended to settings.php on first boot.
 */

// Trust bare 'localhost' (wodby default only trusts *.localhost).
$settings['trusted_host_patterns'][] = '^localhost$';
