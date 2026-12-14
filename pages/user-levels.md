# User Levels

A lot of endpoints can only be used by certain users. When a description says something like "Janitor+", it means that level and everything above it, so Janitors, Moderators, and Admins.

Some things depend on a permission instead, which are given to users individually and aren't tied to their level.

## Levels

On users, `level` is the number and `level_string` is the name.

| Level | Name | Notes |
|---|---|---|
| 0 | Anonymous | Not logged in |
| 10 | Blocked | Banned users |
| 20 | Member | The default for new accounts |
| 30 | Privileged | Has higher limits, and can use colors in DText |
| 40 | Former Staff | Everything Privileged has, with some higher limits |
| 50 | Staff | |
| 60 | Janitor | |
| 70 | Moderator | |
| 80 | Admin | |

Former Staff is below Staff, so they aren't included in Staff+.

## Permissions

| Permission | What it allows |
|---|---|
| Approve Posts (`can_approve_posts`) | Approving and disapproving pending posts. Users with this are usually called approvers. |
| Unrestricted Uploads (`can_upload_free`) | Uploading without having to wait for approval. This can also be earned through upload karma. |
| BD Staff (`is_bd_staff`) | Handling takedowns and the avoid posting list |
| BD Auditor (`is_bd_auditor`) | Viewing other users' DMails, for audits |
| Replacements Beta (`replacements_beta`) | Submitting post replacements without being staff |

You can see if you have `can_approve_posts` or `can_upload_free` in the [current user](/#/Users) response.

There are also a few that take something away, like `no_flagging` and `no_uploading`.

## Limits

| Limit | Member | Privileged+ | Former Staff+ | Staff+ |
|---|---|---|---|---|
| Write requests per minute | 60 | 90 | 120 | 120 |
| API keys | 8 | 15 | 15 | 30 |

Upload limits aren't in here because they depend on your upload history, not your level. For those, see `base_upload_limit` and the upload limit endpoint under [Users](/#/Users).
