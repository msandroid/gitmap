# gitmap

![Overview: gitmap maps GitHub repositories in 3D by language, field, and quality](docs/overview.jpg)

Map popular GitHub repositories in 3D by **language**, **field**, and **quality**.

| Path | Role |
| --- | --- |
| [`app/`](app/) | Minimal static web app (no build, no deps) |
| [`matlab/`](matlab/) | MATLAB linked 2D+3D plotting (`plot_gitmap_linked`) |
| [`data/`](data/) | Repository snapshot CSV / JSONL |
| [`docs/overview.jpg`](docs/overview.jpg) | Overview illustration |

## App (lightest)

```bash
cd app
python3 -m http.server 8080
```

Open http://localhost:8080 — vanilla HTML/JS only (`index.html` + `data.json`).

## Dataset

- Local snapshot: `data/github_repos_by_language.jsonl` / `.csv`
- Hugging Face: [aoiandroid/gitmap-github-repos-by-language](https://huggingface.co/datasets/aoiandroid/gitmap-github-repos-by-language)

### Columns

| column | meaning |
| --- | --- |
| `language` | Primary language (search filter) |
| `field` | Inferred domain from topics + description |
| `quality_score` | Heuristic from stars, fork ratio, issue density, freshness (not commit volume) |

## MATLAB

Primary comparison is **2D facets by language** (field × quality). 3D is a secondary overview. Colors use the Okabe-Ito palette.

```matlab
addpath('matlab')
plot_gitmap_linked                      % recommended: 2D + 3D + table
plot_gitmap_2d_facets                   % 2D only
plot_gitmap_3d                          % 3D only
demo_gitmap                             % opens linked view
```

| File | Role |
| --- | --- |
| `plot_gitmap_linked.m` | Linked 2D facets + 3D + data table |
| `plot_gitmap_2d_facets.m` | Primary 2D view |
| `plot_gitmap_3d.m` | Secondary 3D overview |
| `gitmap_okabe_ito.m` | Color-vision-friendly categorical colors |
| `load_gitmap_data.m` | CSV loader |

Click a point or select a table row to highlight the same repo across views.

## Notes

`quality_score` is for visualization only, not an official GitHub metric.
