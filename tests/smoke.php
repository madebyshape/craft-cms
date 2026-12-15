<?php
/**
 * Craft smoke tests
 *
 * Boots Craft and checks that:
 *  - every Twig template compiles
 *  - every section, page type and block type has a template
 *  - real requests to the web server return the right status codes, including
 *    a temporary page that uses every block type (deleted again afterwards)
 *
 * Run inside the DDEV web container with `make test`, or directly with
 * `php tests/smoke.php`. Exits non-zero when any check fails.
 */

use craft\elements\Entry;
use craft\fields\Matrix;
use craft\helpers\App;
use craft\web\View;

require dirname(__DIR__) . '/bootstrap.php';

/** @var craft\console\Application $app */
$app = require CRAFT_VENDOR_PATH . '/craftcms/cms/bootstrap/console.php';

if (!Craft::$app->getIsInstalled()) {
    fwrite(STDERR, "Craft isn't installed. Run `make install` first.\n");
    exit(1);
}

// Requests go straight to the web server in this container.
const BASE_URL = 'http://127.0.0.1';

$failed = 0;

/**
 * Runs one check. The callback returns a list of problems; an empty list passes.
 */
function check(string $name, callable $fn): void
{
    global $failed;

    try {
        $problems = $fn();
    } catch (Throwable $e) {
        $problems = [get_class($e) . ': ' . $e->getMessage()];
    }

    if (empty($problems)) {
        echo "  \033[32m✓\033[0m {$name}\n";
        return;
    }

    $failed++;
    echo "  \033[31m✗\033[0m {$name}\n";
    foreach ($problems as $problem) {
        echo "      - {$problem}\n";
    }
}

function request(string $path): array
{
    $response = Craft::createGuzzleClient()->get(BASE_URL . $path, [
        'http_errors' => false,
        'allow_redirects' => false,
        'timeout' => 30,
    ]);

    return [$response->getStatusCode(), (string)$response->getBody()];
}

function expectStatus(string $path, int $expected, ?string $contains = null): array
{
    [$status, $body] = request($path);
    $problems = [];

    if ($status !== $expected) {
        $problems[] = "GET {$path} returned {$status}, expected {$expected}";
        if (preg_match('/<title>(.*?)<\/title>/s', $body, $m)) {
            $problems[] = 'Page title: ' . trim(html_entity_decode($m[1]));
        }
    }

    if ($contains !== null && !str_contains($body, $contains)) {
        $problems[] = "GET {$path} doesn't contain \"{$contains}\"";
    }

    return $problems;
}

$view = Craft::$app->getView();
$view->setTemplateMode(View::TEMPLATE_MODE_SITE);
$templatesPath = Craft::$app->getPath()->getSiteTemplatesPath();

echo "\nTemplates\n";

check('Every Twig template compiles', function () use ($view, $templatesPath) {
    $twig = $view->getTwig();
    $problems = [];
    $files = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($templatesPath, FilesystemIterator::SKIP_DOTS));

    foreach ($files as $file) {
        if ($file->getExtension() !== 'twig') {
            continue;
        }

        $name = substr($file->getPathname(), strlen($templatesPath) + 1);

        try {
            $twig->compileSource($twig->getLoader()->getSourceContext($name));
        } catch (Throwable $e) {
            $problems[] = "{$name}: {$e->getMessage()}";
        }
    }

    return $problems;
});

check('Every section has its template', function () use ($view) {
    $problems = [];

    foreach (Craft::$app->getEntries()->getAllSections() as $section) {
        foreach ($section->getSiteSettings() as $siteSettings) {
            if ($siteSettings->hasUrls && $siteSettings->template && !$view->doesTemplateExist($siteSettings->template)) {
                $problems[] = "Section \"{$section->handle}\" uses missing template {$siteSettings->template}";
            }
        }
    }

    return $problems;
});

check('Every page type has a _pages/types template', function () use ($view) {
    $problems = [];

    foreach (Craft::$app->getEntries()->getAllSections() as $section) {
        foreach ($section->getSiteSettings() as $siteSettings) {
            if (!str_starts_with((string)$siteSettings->template, '_pages/')) {
                continue 2;
            }
        }

        foreach ($section->getEntryTypes() as $entryType) {
            if (!$view->doesTemplateExist("_pages/types/{$entryType->handle}")) {
                $problems[] = "Missing templates/_pages/types/{$entryType->handle}.twig (section \"{$section->handle}\")";
            }
        }
    }

    return $problems;
});

check('Every block type has a _blocks template', function () use ($view) {
    $field = Craft::$app->getFields()->getFieldByHandle('blocks');

    if (!$field instanceof Matrix) {
        return ['No "blocks" Matrix field found'];
    }

    $problems = [];

    foreach ($field->getEntryTypes() as $entryType) {
        if (!$view->doesTemplateExist("_blocks/{$entryType->handle}")) {
            $problems[] = "Missing templates/_blocks/{$entryType->handle}.twig";
        }
    }

    return $problems;
});

echo "\nPages\n";

$cpTrigger = Craft::$app->getConfig()->getGeneral()->cpTrigger;

check("Control panel login returns 200", fn() => expectStatus("/{$cpTrigger}/login", 200));

// In dev mode Craft shows its debug page instead of the 404 template, so only the
// status is checked here. The template itself is rendered below.
check('A missing page returns 404', fn() => expectStatus('/smoke-test-missing-' . bin2hex(random_bytes(4)), 404));

check('The exception templates render', function () use ($view) {
    // Visitors only see these templates with dev mode off, where Twig's strict
    // variables are off too, so render them the same way.
    $twig = $view->getTwig();
    $twig->disableStrictVariables();
    $problems = [];
    $templates = [
        '_exceptions/404' => 'Page Not Found',
        '_exceptions/error' => '<!doctype html>',
        '_exceptions/offline' => '<!doctype html>',
    ];

    foreach ($templates as $template => $contains) {
        $html = $view->renderTemplate($template, [
            'statusCode' => 500,
            'message' => 'Smoke test',
            'line' => 0,
            'file' => '',
        ]);

        if (!str_contains($html, $contains)) {
            $problems[] = "{$template} doesn't contain \"{$contains}\"";
        }
    }

    return $problems;
});

check('A page with every block type returns 200', function () {
    $section = Craft::$app->getEntries()->getSectionByHandle('pages');
    $field = Craft::$app->getFields()->getFieldByHandle('blocks');

    if (!$section || !$field instanceof Matrix) {
        return ['Needs the "pages" section and the "blocks" field'];
    }

    $entryType = $section->getEntryTypes()[0];
    $blocks = [];

    foreach ($field->getEntryTypes() as $i => $blockType) {
        $blocks["new{$i}"] = ['type' => $blockType->handle, 'enabled' => true, 'fields' => []];
    }

    $entry = new Entry([
        'sectionId' => $section->id,
        'typeId' => $entryType->id,
        'title' => 'Smoke test',
        'slug' => 'smoke-test-' . bin2hex(random_bytes(4)),
    ]);

    if ($entryType->getFieldLayout()->getFieldByHandle('blocks')) {
        $entry->setFieldValue('blocks', ['entries' => $blocks, 'sortOrder' => array_keys($blocks)]);
    }

    // Craft sets the URI while validating, and validation is skipped below so
    // required fields don't block the save, so set it here.
    Craft::$app->getElements()->setElementUri($entry);

    if (!Craft::$app->getElements()->saveElement($entry, false)) {
        return ['Could not save the test page'];
    }

    try {
        return expectStatus('/' . $entry->uri, 200, '<!doctype html>');
    } finally {
        Craft::$app->getElements()->deleteElement($entry, true);
    }
});

echo "\n";

if ($failed) {
    echo "\033[31m{$failed} check(s) failed\033[0m\n\n";
    exit(1);
}

echo "\033[32mAll Craft checks passed\033[0m\n\n";
exit(0);
