# DB Exports

Once a day, e621 dumps its public data into gzipped CSV files. If you want every post or every tag, download these rather than crawling the API.

## Files

[`GET /db_exports.json`](/#/System) returns the list of files. `checksum` is SHA-256.

```json
{
  "name": "tags",
  "file_name": "tags.csv.gz",
  "file_size": 12345678,
  "checksum": "6232313544187da61ca88998d10e639f3634e2df0326fcd6c0a099c3a4ae2dd5",
  "updated_at": "2026-11-07T23:00:08.613-05:00",
  "url": "https://static1.e621.net/data/db_export/tags.csv.gz"
}
```

New exports are generated at 04:00 UTC and replace the old ones under the same name, so check `updated_at` or `checksum` to see if there's a new one.

| Export | Contents |
|---|---|
| `posts` | Every post, including deleted ones (~2 GB) |
| `post_versions` | Every post edit (~10 GB) |
| `post_replacements` | Post replacements |
| `tags` | Every tag, with its category and post count |
| `tag_aliases` | Tag aliases, with their votes |
| `tag_implications` | Tag implications, with their votes |
| `bulk_update_requests` | Bulk update requests |
| `artists` | Artists |
| `notes` | Every note, including inactive ones |
| `pools` | Pools, with their post ids |
| `wiki_pages` | Wiki pages, with their DText bodies |

## Columns

The first row of each file has the column names. These are the columns for some of the exports:

| Export | Columns |
|---|---|
| `posts` | `id`, `uploader_id`, `created_at`, `md5`, `source`, `rating`, `image_width`, `image_height`, `tag_string`, `locked_tags`, `fav_count`, `file_ext`, `parent_id`, `change_seq`, `approver_id`, `file_size`, `comment_count`, `description`, `duration`, `updated_at`, `is_deleted`, `is_pending`, `is_flagged`, `score`, `up_score`, `down_score`, `is_rating_locked`, `is_status_locked`, `is_note_locked`, `bg_color`, `last_noted_at`, `last_commented_at` |
| `tags` | `id`, `name`, `category`, `post_count`, `created_at`, `updated_at`, `is_locked` |
| `tag_aliases` | `id`, `antecedent_name`, `consequent_name`, `created_at`, `status`, `forum_post_id`, `forum_topic_id`, `reason`, `updated_at`, `creator_id`, `approver_id`, `post_count`, `down_votes`, `meh_votes`, `up_votes` |
| `notes` | `id`, `post_id`, `creator_id`, `x`, `y`, `width`, `height`, `body`, `is_active`, `version`, `created_at`, `updated_at` |
| `pools` | `id`, `name`, `created_at`, `updated_at`, `creator_id`, `description`, `is_active`, `category`, `post_ids` |
| `wiki_pages` | `id`, `created_at`, `updated_at`, `title`, `body`, `creator_id`, `updater_id`, `is_locked`, `parent` |

## Usage Notes

The `category` column in `tags` is a number, which you can look up in [Tag Categories](/tag-categories/). Arrays, like `post_ids` in `pools`, are in PostgreSQL's format (`{1,2,3}`). `posts` doesn't have file URLs, but they're based on the `md5`. See [Post Files](/post-files/) for how that works.

If you need anything newer than the export, take the highest id in it and get the rest from the API with `page=a<id>`. This is explained in [Pagination](/pagination/#iterating-everything). It will only get you new records, not changes to ones you already have.
