<?php

declare(strict_types=1);

namespace Drupal\lit_ssr_wasm\Service;

/**
 * Manages a persistent lit-ssr process for rendering web components.
 *
 * The lit-ssr binary embeds a WASM module containing the Lit SSR engine
 * and component definitions. It uses a NUL-delimited read-loop protocol:
 * write HTML\0 to stdin, read rendered HTML\0 from stdout.
 *
 * The WASM instance stays warm across renders, so after a one-time
 * ~350ms cold start, each render takes about 0.32ms.
 */
final class LitSsrRenderer {

  /** @var resource|null */
  private $process = NULL;

  /** @var resource[] */
  private array $pipes = [];

  /**
   * Render HTML through the lit-ssr WASM binary.
   *
   * @param string $html
   *   The HTML string containing web components to render.
   *
   * @return string
   *   The rendered HTML with Declarative Shadow DOM, or the
   *   original HTML if rendering fails.
   */
  public function render(string $html): string {
    $this->ensureProcess();

    fwrite($this->pipes[0], $html . "\0");
    fflush($this->pipes[0]);

    $result = '';
    while (($ch = fread($this->pipes[1], 1)) !== FALSE && $ch !== "\0" && $ch !== '') {
      $result .= $ch;
    }

    return $result ?: $html;
  }

  /**
   * Start the lit-ssr process if not already running.
   */
  private function ensureProcess(): void {
    if ($this->process !== NULL && proc_get_status($this->process)['running']) {
      return;
    }

    $binary = self::getBinaryPath();
    if (!is_executable($binary)) {
      throw new \RuntimeException("lit-ssr binary not found or not executable: $binary");
    }

    $this->process = proc_open(
      [$binary],
      [
        0 => ['pipe', 'r'],
        1 => ['pipe', 'w'],
        2 => ['pipe', 'w'],
      ],
      $this->pipes,
    );

    if (!is_resource($this->process)) {
      throw new \RuntimeException('Failed to start lit-ssr process');
    }
  }

  /**
   * Resolve the platform-specific binary path.
   *
   * Binaries are named lit-ssr-{os}-{arch} following the convention:
   *   linux-x64, linux-arm64, darwin-x64, darwin-arm64, win32-x64, win32-arm64
   */
  private static function getBinaryPath(): string {
    $binDir = __DIR__ . '/../../bin';

    $os = match (PHP_OS_FAMILY) {
      'Linux' => 'linux',
      'Darwin' => 'darwin',
      'Windows' => 'win32',
      default => throw new \RuntimeException('Unsupported OS: ' . PHP_OS_FAMILY),
    };

    $arch = match (php_uname('m')) {
      'x86_64', 'amd64' => 'x64',
      'aarch64', 'arm64' => 'arm64',
      default => throw new \RuntimeException('Unsupported architecture: ' . php_uname('m')),
    };

    $name = "lit-ssr-$os-$arch";
    if ($os === 'win32') {
      $name .= '.exe';
    }

    return "$binDir/$name";
  }

  /**
   * Clean up the process on shutdown.
   */
  public function __destruct() {
    if ($this->process !== NULL) {
      @fclose($this->pipes[0]);
      @fclose($this->pipes[1]);
      @fclose($this->pipes[2]);
      @proc_close($this->process);
    }
  }

}
