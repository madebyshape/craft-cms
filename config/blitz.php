<?php
/**
 * @copyright Copyright (c) PutYourLightsOn
 */

/**
 * Blitz config.php
 *
 * This file exists only as a template for the Blitz settings.
 * It does nothing on its own.
 *
 * Don't edit this file, instead copy it to 'craft/config' as 'blitz.php'
 * and make your changes there to override default settings.
 *
 * Once copied to 'craft/config', this file will be multi-environment aware as
 * well, so you can have different settings groups for each environment, just as
 * you do for 'general.php'
 */

use craft\helpers\App;

// Servd runs its own Redis-backed edge (static) cache. When deployed there we let
// Blitz drive Servd's Static Cache Purger so cached pages are served at the edge
// (bypassing PHP) and purged correctly on content changes. Anywhere else we fall
// back to Blitz's default DummyPurger.
$isServd = App::env('FILESYSTEM_TYPE') === 'servd';

return [
    '*' => [
        'cachingEnabled' => true,
        'cacheStorageType' => 'putyourlightson\blitz\drivers\storage\YiiCacheStorage',
        'cacheStorageSettings' => [],
        'cachePurgerType' => $isServd
            ? 'servd\AssetStorage\Blitz\CachePurger'
            : 'putyourlightson\blitz\drivers\purgers\DummyPurger',
        'cachePurgerSettings' => [],
        'includedUriPatterns' => [
            ['uriPattern' => '.*']
        ],
        'excludedUriPatterns' => [
            ['uriPattern' => 'dynamic/.*']
        ],
        'includedQueryStringParams' => [
            ['queryStringParam' => '.*']
         ],
        'clearCacheAutomatically' => true,
        'warmCacheAutomatically' => true,
        'refreshCacheAutomaticallyForGlobals' => true,
        'queueJobTtr' => 600, // 10 mins
        'queryStringCaching' => 0,
        'debug' => true
    ],
    'dev' => [
        'cachingEnabled' => false,
        'cacheStorageType' => 'putyourlightson\blitz\drivers\storage\FileStorage',
        'cacheStorageSettings' => ['folderPath' => '@root/cache/blitz']
    ],
    'staging' => [
    ],
    'production' => [
        'debug' => false
    ]
];
