<?php

/**
 * Named Imager X transforms. Each key matches a value of the Aspect Ratio field,
 * so templates can pass it straight in, e.g.
 * craft.imagerx.transformImage(image, entry.aspectRatio.value)
 */

$widths = array_map(fn($width) => ['width' => $width], [400, 800, 1200, 1600, 2000, 2400]);

return [
    'noRatio' => [
        'transforms' => $widths,
        'defaults' => []
    ],
    '16x9' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 16/9
        ]
    ],
    '21x9' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 21/9
        ]
    ],
    '4x3' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 4/3
        ]
    ],
    '3x2' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 3/2
        ]
    ],
    '1x1' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 1/1
        ]
    ],
    '4x5' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 4/5
        ]
    ],
    '3x4' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 3/4
        ]
    ],
    '9x16' => [
        'transforms' => $widths,
        'defaults' => [
            'ratio' => 9/16
        ]
    ]
];
