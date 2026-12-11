"""Normalize each numeric CSV row to zero mean and unit population variance."""

import argparse
import csv
import math
from statistics import mean, pstdev
import sys


def normalize_row(values):
    if not values or not all(math.isfinite(value) for value in values):
        raise ValueError("expected a nonempty row of finite numbers")
    _, exponent = math.frexp(max(map(abs, values)))
    scaled = [math.ldexp(value, -exponent) for value in values]
    shifted = [value - scaled[0] for value in scaled]
    center = mean(shifted)
    deviation = pstdev(shifted)
    if deviation == 0:
        return [0.0] * len(values)
    return [(value - center) / deviation for value in shifted]


def normalize_csv(source, destination):
    reader = csv.reader(source, strict=True)
    writer = csv.writer(destination, lineterminator="\n")
    for row in reader:
        if not row:
            continue
        try:
            normalized = normalize_row([float(field) for field in row])
        except ValueError as error:
            raise ValueError(f"invalid numeric CSV at line {reader.line_num}: {error}") from error
        writer.writerow(normalized)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", help="headerless UTF-8 CSV file")
    args = parser.parse_args()
    try:
        with open(args.input, encoding="utf-8-sig", newline="") as source:
            normalize_csv(source, sys.stdout)
    except (OSError, ValueError, csv.Error) as error:
        parser.exit(1, f"zeromean: {error}\n")


if __name__ == "__main__":
    main()
