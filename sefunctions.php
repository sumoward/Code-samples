<?php

declare(strict_types=1);

/**
 * @param list<list<array{url: string, title: string}>> $rankings
 * @return list<array{url: string, title: string, score: int}>
 */
function aggregateSearchResults(array $rankings): array
{
    $results = [];
    foreach ($rankings as $ranking) {
        $seen = [];
        $score = count($ranking);
        foreach ($ranking as $result) {
            $url = $result['url'];
            if (!isset($seen[$url])) {
                $seen[$url] = true;
                $results[$url] ??= ['url' => $url, 'title' => $result['title'], 'score' => 0];
                $results[$url]['score'] += $score;
            }
            $score--;
        }
    }
    $results = array_values($results);
    usort($results, static fn (array $a, array $b): int =>
        ($b['score'] <=> $a['score']) ?: strcmp($a['url'], $b['url'])
    );
    return $results;
}
