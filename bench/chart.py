#!/usr/bin/env python3
"""Draws assets/speed-*.svg from the table of speeds in README.md."""
import math, pathlib, re
root = pathlib.Path(__file__).parent.parent
rows = re.findall(r"^\| (\w+) \| ([\d.]+)× \| ([\d.]+)× \|$", (root / "README.md").read_text(), re.M)
assert len(rows) == 24, len(rows)

def chart(name, column, other, ticks, left):
    data = sorted(((float(r[column]), r[0], r[column]) for r in rows), reverse=True)
    lo, hi = math.log(ticks[0]), math.log(ticks[-1])
    x = lambda v: round(left + (635 - left) * (math.log(v) - lo) / (hi - lo), 1)
    one, y = x(1), lambda i: 95 + 22 * i
    # A bar goes from 1× to its value and is round at that end.
    def bar(i, v):
        w, d = max(abs(x(v) - one), 2), 1 if v >= 1 else -1
        r = min(4, w)
        return (f'<path d="M{one} {y(i)}h{d * (w - r):.1f}a{r} {r} 0 0 {int(d > 0)} {d * r} {r}v{16 - 2 * r}'
                f'a{r} {r} 0 0 {int(d > 0)} {-d * r} {r}H{one}Z" fill="{"#dc1f3a" if d > 0 else "#8a8380"}"/>')
    label = f"O++ speed compared with {other} on 24 benchmarks, from {data[0][2]}× for {data[0][1]} to {data[-1][2]}× for {data[-1][1]}"
    note = "Logarithmic scale. Grey: O++ is slower." if data[-1][0] < 1 else "Logarithmic scale."
    out = f'''<svg xmlns="http://www.w3.org/2000/svg" width="720" height="664" viewBox="0 0 720 664" role="img" aria-labelledby="title">
  <title id="title">{label}</title>
  <rect x="1" y="1" width="718" height="662" rx="18" fill="#0e0e0e" stroke="#3a3a3a" stroke-width="2"/>
  <g font-family="system-ui, -apple-system, 'Segoe UI', 'Noto Sans', sans-serif" fill="#fff4ed">
    <text x="24" y="38" font-size="20" font-weight="700">O++ speed compared with {other}</text>
    <text x="24" y="60" font-size="14" fill="#b8b0ac">CPU cycles, 24 benchmarks. {note}</text>
    <path d="{"".join(f"M{x(t)} 86V620" for t in ticks)}" stroke="#2b2b2b"/>
    {"".join(bar(i, v) for i, (v, _, _) in enumerate(data))}
    <path d="M{one} 86V620" stroke="#b8b0ac" stroke-width="1.5" stroke-dasharray="6 4"/>
    <g font-size="14">{"".join(f'<text x="102" y="{y(i) + 12}" text-anchor="end">{n}</text><text x="{max(x(v), one) + 10:.1f}" y="{y(i) + 12}">{s}×</text>' for i, (v, n, s) in enumerate(data))}</g>
    <g font-size="13" text-anchor="middle" fill="#b8b0ac">{"".join(f'<text x="{x(t)}" y="640">{t:g}×</text>' for t in ticks)}</g>
  </g>
</svg>
'''
    (root / f"assets/{name}.svg").write_text(out)

chart("speed-dark", 1, "PUC Lua", [1, 3, 10, 30, 100, 300], 112)
chart("speed-luajit-dark", 2, "LuaJIT", [.5, 1, 2, 5, 10, 20, 50], 112)
