---
license: mit
task_categories:
  - text-classification
  - other
language:
  - en
tags:
  - github
  - repositories
  - programming-languages
  - software-quality
  - topic-classification
pretty_name: GitMap GitHub Repos by Language
size_categories:
  - n<1K
---

# GitMap — GitHub repositories by language

Snapshot of popular GitHub repositories grouped by primary language, with inferred **field** (domain) and a derived **quality_score** for 3D mapping (language × field × quality).

## Columns

| column | description |
| --- | --- |
| `repo` | `owner/name` |
| `language` | GitHub search language filter |
| `field` | inferred domain from topics + description |
| `quality_score` | 0–100 composite (relative stars, fork ratio, issue density, freshness) |
| `stars` / `forks` / `open_issues` | GitHub counts at fetch time |
| `age_days` / `recency_days` | derived from created/updated timestamps |
| `topics` | comma-separated topics |
| `description` | repo description |
| `created_at` / `updated_at` / `fetched_at` | ISO timestamps |

## Languages in this snapshot

Python, TypeScript, JavaScript, Rust, Go (top starred per language via GitHub Search API).

## Notes

- `field` is rule-based, not human-labeled.
- `quality_score` is a heuristic for visualization, not an official GitHub metric.
- Data is public GitHub metadata; re-fetch for fresher numbers.
