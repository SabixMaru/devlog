# devlog ⚡

A running log of what I actually shipped and learned, one entry at a time.

> Fast shipper energy — not empty streak commits. Every entry here is a real
> thing I built, fixed, or figured out. Click into [`LOG.md`](./LOG.md) to read along.

## How I use it

```powershell
# Log something I did/learned (commits + pushes, stamped to count on my graph)
.\ship.ps1 "Fixed tone detection bug in homhom — was comparing pinyin case-sensitively"

# See what I actually committed today across all my projects (real activity)
.\draft-today.ps1
```

Run `draft-today.ps1` at the end of the day, skim the real commits it pulls from
my other repos, then `ship.ps1` a one-line summary of what mattered.
