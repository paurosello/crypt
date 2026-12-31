"""Run from the Crypt root. Compare process medians across balanced orders."""
import csv
import itertools
import sqlite3
import subprocess
import tempfile
from collections import defaultdict
from pathlib import Path
from statistics import median

routes = ('original', 'cache', 'migrated')
samples = defaultdict(list)
with tempfile.TemporaryDirectory(dir='.build') as tmp, open('study/results.csv', 'w') as output:
    writer = csv.writer(output, lineterminator='\n')
    writer.writerow(['storage','pair','route','work','round','iterations','ns','checksum'])
    for storage in ('file', 'memory'):
        for pair, order in enumerate(itertools.permutations(routes)):
            expected = None
            for route in order:
                path = Path(tmp) / f'{route}{pair}.db'
                data = subprocess.check_output([f'.build/{route}/run', str(path) if storage == 'file' else ':memory:'], text=True)
                timings = defaultdict(list)
                checks = []
                for work, r, n, ns, checksum in csv.reader(data.splitlines()):
                    work = work.removeprefix('MailCase.')
                    writer.writerow([storage, pair, route, work, r, n, ns, checksum])
                    checks.append((work, r, n, checksum))
                    timings[work].append(int(ns)/int(n)/1000)
                if storage == 'file':
                    db = sqlite3.connect(path)
                    checks.extend(db.iterdump())
                    db.close()
                assert len(timings) == 12 and all(len(v) == 6 for v in timings.values())
                assert expected is None or checks == expected, (storage, pair, route)
                expected = checks
                for work, times in timings.items():
                    samples[storage, work, route].append(median(times))
        print(storage, 'original/cache/migrated µs, paired speedup median [min, max]')
        for work in timings:
            a, b, c = [samples[storage, work, route] for route in routes]
            ratios = [x/y for x, y in zip(a, c)]
            print(work, *(f'{f:.3f}' for f in (median(a), median(b), median(c), median(ratios), min(ratios), max(ratios))))
