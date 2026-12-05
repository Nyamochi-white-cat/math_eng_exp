"""Rank distinct local spectral maxima from the saved assignment 6 output."""
from pathlib import Path
import math


def read_blocks(path):
    blocks = []
    rows = []
    for line in path.read_text().splitlines():
        if line.startswith('# N:'):
            if rows:
                blocks.append(rows)
            rows = []
        elif line.strip() and not line.startswith('#'):
            k, power = map(float, line.split())
            if not k.is_integer() or not math.isfinite(power) or power < 0:
                raise ValueError(f'Invalid spectrum in {path}')
            rows.append((int(k), power))
    if rows:
        blocks.append(rows)
    if len(blocks) != 2 or any([k for k, _ in b] != list(range(129)) for b in blocks):
        raise ValueError(f'Expected two spectra with k=0..128 in {path}')
    return blocks


lines = ['# Exclude k=0..3 (frequency <= 3/512 ka^-1) from peak selection.',
         '# start_index start_age_ka window(0=Rectangular,1=Parzen) rank k frequency_ka^-1 period_ka power']
for start in (0, 34, 68, 102, 136):
    for window, rows in enumerate(read_blocks(Path(f'data/assignment6_start{start}.dat'))):
        # Exclude k=0..3 and endpoints; compare against original neighbors.
        peaks = [(k, power) for j, (k, power) in enumerate(rows[1:-1], 1)
                 if k >= 4 and power > rows[j - 1][1] and power > rows[j + 1][1]]
        peaks.sort(key=lambda row: (-row[1], row[0]))
        if len(peaks) < 3:
            raise ValueError(f'Fewer than three local peaks: start={start}, window={window}')
        for rank, (k, power) in enumerate(peaks[:3], 1):
            lines.append(f'{start} {2*start} {window} {rank} {k} {k/512:.9g} {512/k:.9g} {power:.9g}')
Path('data/assignment6_peak_periods.dat').write_text('\n'.join(lines) + '\n')
