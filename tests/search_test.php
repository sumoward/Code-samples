<?php

declare(strict_types=1);

require __DIR__ . '/../class_lib.php';
require __DIR__ . '/../sefunctions.php';

function verify(bool $condition, string $description): void
{
    if (!$condition) {
        throw new RuntimeException($description);
    }
}

$a = ['url' => 'https://example.com/a', 'title' => 'A'];
$b = ['url' => 'https://example.com/b', 'title' => 'B'];
$c = ['url' => 'https://example.com/c', 'title' => 'C'];

$ranking = aggregateSearchResults([[$b, $a, $a], [$c, $a], []]);
verify(array_column($ranking, 'url') === [$a['url'], $b['url'], $c['url']], 'rank and tie order');
verify(array_column($ranking, 'score') === [3, 3, 2], 'rank scores without duplicate boost');
verify(aggregateSearchResults([]) === [], 'no results');

$scores = SearchEvaluation::evaluate([$b['url'], $b['url'], $a['url']], [$a['url'], $c['url']]);
verify($scores['precision'] === 0.5 && $scores['recall'] === 0.5, 'precision and recall');
verify($scores['average_precision'] === 0.25 && $scores['f1'] === 0.5, 'AP and F1');
verify(array_sum(SearchEvaluation::evaluate([], [])) == 0, 'empty inputs');

echo "PHP search checks passed\n";
