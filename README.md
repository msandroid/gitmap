# gitmap

![Overview: gitmap maps GitHub repositories in 3D by language, field, and quality](docs/overview.jpg)

Map popular GitHub repositories in 3D by **language**, **field**, and **quality**.

## Dataset

- Local snapshot: `data/github_repos_by_language.jsonl` / `.csv`
- Hugging Face: [aoiandroid/gitmap-github-repos-by-language](https://huggingface.co/datasets/aoiandroid/gitmap-github-repos-by-language)

### Columns

| column | meaning |
| --- | --- |
| `language` | Primary language (search filter) |
| `field` | Inferred domain from topics + description |
| `quality_score` | Heuristic from stars, fork ratio, issue density, freshness (not commit volume) |

## Notes

`quality_score` is for visualization only, not an official GitHub metric.
