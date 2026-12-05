#!/usr/bin/env python3
"""Rebuild report statistics and one table source from saved results; never run experiments.

Usage: python3 results.py (from nla/).
Uses only Python's standard library. Plotting is maintained in main.gp.
"""
from pathlib import Path
from statistics import median
import hashlib
import json
import math

ROOT = Path(__file__).resolve().parent
DATA = ROOT / 'data'
OUT = ROOT / 'report' / 'generated'
SIZES = {1: [100, 200, 400, 800], 2: [100, 200, 400, 800],
         4: [50, 100, 200, 400], 5: [50, 100, 200, 400],
         6: [10, 20, 40, 80], 7: [10, 20, 40, 80]}
METRICS = ['residual', 'relative_error', 'vector_error', 'time_ms', 'iterations']


def triplet(values):
    finite = [x for x in values if math.isfinite(x)]
    return [median(finite), min(finite), max(finite)] if finite else [None] * 3


def number(value):
    if value is None:
        return '--'
    if value == 0:
        return '$0$'
    if abs(value) < 0.001 or abs(value) >= 100000:
        mantissa, exponent = f'{value:.2e}'.split('e')
        return rf'${mantissa}\times 10^{{{int(exponent)}}}$'
    formatted = f'{value:.4g}'
    if 'e' in formatted:
        mantissa, exponent = formatted.split('e')
        return rf'${mantissa}\times 10^{{{int(exponent)}}}$'
    return f'${formatted}$'


def save_table(blocks, name, label, caption, headers, rows):
    lines = [r'\begin{table}[htbp]', r'\centering', r'\small',
             rf'\caption{{{caption}}}\label{{{label}}}',
             r'\setlength{\tabcolsep}{5pt}',
             r'\begin{tabular}{' + 'r' * len(headers) + '}', r'\toprule',
             ' & '.join(headers) + r' \\', r'\midrule']
    lines += [' & '.join(row) + r' \\' for row in rows]
    lines += [r'\bottomrule', r'\end{tabular}', r'\end{table}', '']
    blocks.append('\\newcommand{\\' + name + '}{%\n' + '\n'.join(lines) + '}\n')


def collect():
    results, manifest = {}, {}
    for task, sizes in SIZES.items():
        results[task] = {}
        points = ['# n trial residual relative_error vector_error time_ms iterations success']
        summaries = ['# n then (median min max) for residual, relative_error, vector_error, time_ms, iterations; successes attempts']
        for n in sizes:
            path = DATA / f'assignment{task}_{n}.dat'
            manifest[str(path.relative_to(ROOT))] = hashlib.sha256(path.read_bytes()).hexdigest()
            raw = [[float(v) for v in row.split()] for row in path.read_text().splitlines()[1:] if row.strip()]
            trials = [int(r[0]) for r in raw]
            if task == 6:
                # QR results may be incomplete; accept only a contiguous prefix of 0..99.
                valid_trials = len(raw) <= 100 and trials == list(range(len(raw)))
            else:
                valid_trials = len(raw) == 100 and trials == list(range(100))
            if not valid_trials:
                expected = 'a prefix of trials 0..99' if task == 6 else 'exactly trials 0..99'
                raise ValueError(f'{path}: expected {expected}')
            rows = []
            for row in raw:
                expected_columns = {1: 4, 2: 4, 4: 6, 5: 5, 6: 5, 7: 4}[task]
                if len(row) != expected_columns:
                    raise ValueError(f'{path}: expected {expected_columns} columns, got {len(row)}')
                trial, r, e = row[:3]
                if task in (1, 2):
                    v, t, k = math.nan, row[3] / 1000, math.nan
                elif task in (4, 5):
                    v, t = row[3], row[4] / 1000
                    k = row[5] + 1 if task == 4 else math.nan
                elif task == 7:
                    v, t, k = math.nan, row[3] / 1000, math.nan
                else:
                    v, t, k = math.nan, row[3] / 1000, row[4]
                success = math.isfinite(r) and math.isfinite(e)
                values = [r, e, v, t, k]
                rows.append({'trial': int(trial), 'values': values, 'success': success})
                points.append(' '.join(str(x) for x in [n, int(trial), *values, int(success)]))
            good = [row for row in rows if row['success']]
            stats = {metric: triplet([r['values'][i] for r in good]) for i, metric in enumerate(METRICS)}
            failures = [{'trial': r['trial'], 'time_ms': r['values'][3], 'iterations': r['values'][4]}
                        for r in rows if not r['success']]
            results[task][n] = {'attempts': len(rows), 'successes': len(good), 'metrics': stats, 'failures': failures}
            flat = [x for metric in METRICS for x in stats[metric]]
            summaries.append(' '.join('nan' if x is None else str(x)
                                      for x in [n, *flat, len(good), len(rows)]))
        (OUT / f'task{task}_points.dat').write_text('\n'.join(points) + '\n')
        (OUT / f'task{task}_summary.dat').write_text('\n'.join(summaries) + '\n')
    (OUT / 'summary.json').write_text(json.dumps(results, ensure_ascii=False, indent=2, allow_nan=False) + '\n')
    manifest['aggregation'] = 'successful samples only; median/min/max; task4 iterations=stored iter+1; microseconds/1000=milliseconds'
    (OUT / 'inputs.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n')
    return results


def tables(results):
    blocks = ['% Generated by results.py; table definitions used by main.tex.\n']
    names = {1: 'One', 2: 'Two', 4: 'Four', 5: 'Five', 6: 'Six', 7: 'Seven'}
    for task in (1, 2, 4, 5, 6, 7):
        indices = [0, 1, 3] if task in (1, 2) else [0, 1, 2, 3]
        headers = ['$n$', '$r$']
        if task in (1, 2):
            headers += ['$e_x$', '$t/\\mathrm{ms}$']
        elif task in (4, 5):
            headers += ['$e_\\lambda$', '$e_v$', '$t/\\mathrm{ms}$']
            if task == 4:
                indices += [4]
                headers += ['$K$']
        elif task == 6:
            indices = [0, 1, 3, 4]
            headers = ['$n$', '収束件数', '$r_{\\max}$', '$e_{\\lambda,\\max}$', '$t/\\mathrm{ms}$', '$K$']
        else:
            indices = [0, 1, 3]
            headers = ['$n$', '有効出力数', '$r_{\\max}$', '$e_{\\lambda,\\max}$', '$t/\\mathrm{ms}$']
        rows = []
        for n, item in results[task].items():
            row = [str(n)]
            if task in (6, 7):
                count = f"{item['successes']}/{item['attempts']}" if item['attempts'] else '未収録'
                row += [count]
            for i in indices:
                value = item['metrics'][METRICS[i]][0]
                row.append(f'${value:g}$' if i == 4 and value is not None else number(value))
            rows.append(row)
        if task == 6:
            caption = '課題6の各指標の中央値。収束した試行のみを集計した。'
        elif task == 7:
            caption = '課題7の各指標の中央値（各次数100試行）。有効出力数は残差と相対誤差が有限の件数である。'
        else:
            caption = f'課題{task}の各指標の中央値（各次数100試行）。'
        if task == 4:
            caption += '$K$は行列ベクトル積の実行回数である。'
        save_table(blocks, f'Task{names[task]}Table', f'tab:task{task}', caption, headers, rows)
    rows = []
    for n in SIZES[1]:
        t1 = results[1][n]['metrics']['time_ms'][0]
        t2 = results[2][n]['metrics']['time_ms'][0]
        rows.append([str(n), number(t1), number(t2), number(t2/t1)])
    save_table(blocks, 'TaskThreeTable', 'tab:task3', '消去法とLU法の計算時間中央値の比較。比は中央値どうしの比である。',
               ['$n$', '$t_{\\mathrm{G}}/\\mathrm{ms}$', '$t_{\\mathrm{LU}}/\\mathrm{ms}$', '$t_{\\mathrm{LU}}/t_{\\mathrm{G}}$'], rows)
    rows = []
    for n in SIZES[4]:
        t4 = results[4][n]['metrics']['time_ms'][0]
        t5 = results[5][n]['metrics']['time_ms'][0]
        rows.append([str(n), number(t4), number(t5), number(t4/t5)])
    save_table(blocks, 'TaskFiveComparisonTable', 'tab:task5-comparison',
               'べき乗法と組合せ法の計算時間中央値の比較。比は中央値どうしの比である。',
               ['$n$', '$t_{\\mathrm{power}}/\\mathrm{ms}$', '$t_{\\mathrm{hybrid}}/\\mathrm{ms}$', '$t_{\\mathrm{power}}/t_{\\mathrm{hybrid}}$'], rows)

    rows = []
    for n in SIZES[7]:
        t6 = results[6][n]['metrics']['time_ms'][0]
        t7 = results[7][n]['metrics']['time_ms'][0]
        ratio = t6 / t7 if t6 is not None and t7 not in (None, 0) else None
        rows.append([str(n), number(t6), number(t7), number(ratio)])
    save_table(blocks, 'TaskSevenComparisonTable', 'tab:task7-comparison',
               '無シフトQR法とシフト・減次を用いたQR法の時間中央値の比較。課題6は収束試行、課題7は有効出力を集計した。比は中央値どうしの比である。',
               ['$n$', '$t_6/\\mathrm{ms}$', '$t_7/\\mathrm{ms}$', '$t_6/t_7$'], rows)
    (OUT / 'tables.tex').write_text('\n'.join(blocks))


def main():
    OUT.mkdir(exist_ok=True)
    results = collect()
    tables(results)
    input_count = sum(1 for key in json.loads((OUT / 'inputs.json').read_text()) if key.startswith('data/'))
    attempts = sum(item['attempts'] for item in results[6].values())
    successes = sum(item['successes'] for item in results[6].values())
    print(f'Validated {input_count} input files; rebuilt statistics and generated/tables.tex.')
    print(f"Task 6: {successes} converged / {attempts} recorded trials (400 expected across n=10,20,40,80).")
    for n, item in results[6].items():
        if item['attempts'] < 100:
            print(f"Task 6 n={n}: {item['attempts']}/100 trials recorded.")
    valid7 = sum(item['successes'] for item in results[7].values())
    print(f'Task 7: {valid7} finite outputs / 400 recorded trials; iterations are not recorded.')


if __name__ == '__main__':
    main()
