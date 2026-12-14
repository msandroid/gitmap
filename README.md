# gitmap

![Overview: gitmap maps GitHub repositories in 3D by language, field, and quality](docs/overview.jpg)

Map popular GitHub repositories in 3D by **language**, **field**, and **quality**.

| Path | Role |
| --- | --- |
| [`matlab/`](matlab/) | MATLAB 3D plotting (`plot_gitmap_3d`, `demo_gitmap`) |
| [`data/`](data/) | Repository snapshot CSV / JSONL |
| [`docs/overview.jpg`](docs/overview.jpg) | Overview illustration |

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

```matlab
addpath('matlab')
plot_gitmap_3d                          % all languages
plot_gitmap_3d('Language', 'Python')    % one language
demo_gitmap                             % opens both views
```

- `matlab/load_gitmap_data.m` — load CSV
- `matlab/plot_gitmap_3d.m` — 3D scatter (X=language, Y=field, Z=quality)
- `matlab/demo_gitmap.m` — quick demo

Click a point in the figure to see repo details.

## Notes

`quality_score` is for visualization only, not an official GitHub metric.
