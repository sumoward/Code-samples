<?php

declare(strict_types=1);

final class SearchEvaluation
{
    /**
     * @param list<string> $retrieved
     * @param list<string> $relevant
     * @return array{precision: float, recall: float, average_precision: float, f1: float}
     */
    public static function evaluate(array $retrieved, array $relevant): array
    {
        $retrieved = array_values(array_unique($retrieved));
        $relevant = array_fill_keys($relevant, true);
        $hits = 0;
        $precisionSum = 0.0;
        foreach ($retrieved as $index => $url) {
            if (isset($relevant[$url])) {
                $hits++;
                $precisionSum += $hits / ($index + 1);
            }
        }
        $precision = $retrieved ? $hits / count($retrieved) : 0.0;
        $recall = $relevant ? $hits / count($relevant) : 0.0;

        return [
            'precision' => $precision,
            'recall' => $recall,
            'average_precision' => $relevant ? $precisionSum / count($relevant) : 0.0,
            'f1' => $hits ? 2 * $precision * $recall / ($precision + $recall) : 0.0,
        ];
    }
}
