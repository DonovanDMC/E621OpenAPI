# Search Syntax

This is everything you can put in the `tags` parameter of [`GET /posts.json`](/#/Posts). It also works anywhere else that takes a post search, like `search[post_tags_match]`. Most of it comes from e621's [cheatsheet](https://e621.net/wiki_pages/e621:cheatsheet), with some extra notes for the API.

- [Basics](#basics)
- [Sorting](#sorting)
- [User Metatags](#user-metatags)
- [Post Metatags](#post-metatags)
- [Range Syntax](#range-syntax)
- [Saved Searches](#saved-searches)
- [Deleted Posts](#deleted-posts)

## Basics

| Search | What it does |
|---|---|
| `cat dog` | Posts tagged with both `cat` and `dog`. Tags are separated by spaces. |
| `red_panda` | Words within a tag are separated by underscores. |
| `~cat ~dog` | Posts tagged with `cat`, `dog`, or both. |
| `-chicken` | Posts not tagged with `chicken`. |
| `fox -chicken` | Posts tagged with `fox`, but not `chicken`. |
| `african_*` | Posts with any tag starting with `african_`. Only the 40 most used matching tags are checked. |
| `-african_*` | Posts with no tags starting with `african_`. |
| `( ~cat ~tiger ) ( ~dog ~wolf )` | Posts with `cat` or `tiger`, and `dog` or `wolf`. |

You can use up to 40 tags in a search, and metatags count towards that.

Parentheses need a space on both sides. `( cat )` is a group, but `(cat)` is a tag. You can put `-` or `~` before a group, like `~( felid -leopard ) ~( leopard tiger )`, and groups can be nested up to 10 levels deep.

You can't use `~` with a wildcard. `~african_*` looks for a tag with that exact name, so you won't find anything.

If the value of a metatag has spaces in it, wrap it in double quotes: `description:"hello there"`.

## Sorting

If you don't pick an order you'll get the newest posts first, which is the same as `order:id_desc`. You can reverse almost all of these by adding `_asc` to the end or `-` to the start, so `order:score_asc` and `-order:score` are the same.

| Search | What it does |
|---|---|
| `order:id` | Oldest to newest |
| `order:id_desc` | Newest to oldest |
| `order:score` | Highest score first |
| `order:favcount` | Most favorites first |
| `order:comment_count` | Most comments first. Hidden comments aren't counted. |
| `order:comment` | Most recently commented first |
| `order:comment_bumped` | Most recently bumped by a comment first |
| `order:note` | Most recently noted first |
| `order:created` | Newest post date first |
| `order:updated` | Most recently updated first |
| `order:change` | Highest change sequence first |
| `order:mpixels` | Largest resolution first |
| `order:filesize` | Largest file size first |
| `order:duration` | Longest videos and animations first |
| `order:landscape` | Wide and short first |
| `order:portrait` | Tall and thin first |
| `order:tagcount` | Most tags first |
| `order:<category>_tags` | Most tags of a category first, like `order:species_tags` |
| `order:md5` | Highest MD5 first |
| `order:deleted` | Most recently deleted first. Includes deleted posts. |
| `order:flagged` | Most recently flagged first |
| `order:hot` | The order used by the "Hot" page. Cannot be reversed. |
| `order:random` | Random order. Cannot be reversed. |
| `randseed:<number>` | Random order, but always the same for the same seed. Use this if you need more than one page. |

Some of these have other names that also work: `created_at`, `updated_at`, `comm`, `comm_bumped`, `comm_count`, `size` (filesize), `ratio`/`aspect_ratio`, `rank` (hot), and `<short>tags` (like `spectags`).

You can also set the number of posts per page with `limit:`, up to 320. It does the same thing as the `limit` query parameter.

## User Metatags

These take a username, an id with `!` before it (`user:!17633`), or `me` for yourself.

| Search | What it does |
|---|---|
| `user:Bob` | Posts uploaded by Bob |
| `user_id:17633` | Posts uploaded by the user with id 17633. Doesn't support `!` or `me`. |
| `fav:Bob` / `favoritedby:Bob` | Posts favorited by Bob. Fails if Bob's favorites are hidden. |
| `approver:Bob` | Posts approved by Bob. Also accepts `any` and `none`. |
| `deletedby:Bob` / `deleter:Bob` | Posts deleted by Bob |
| `commenter:Bob` / `comm:Bob` | Posts commented on by Bob. Also accepts `any` and `none`. |
| `noter:Bob` | Posts with notes written by Bob. Also accepts `any` and `none`. |
| `noteupdater:Bob` | Posts with notes updated by Bob |
| `voted:me` / `vote:me` | Posts you voted on |
| `upvote:me` / `votedup:me` / `upvoted:me` / `voteup:me` | Posts you upvoted |
| `downvote:me` / `voteddown:me` / `downvoted:me` / `votedown:me` | Posts you downvoted |
| `flagger:Bob` / `flaggedby:Bob` | Posts flagged by Bob. Staff only. |

Unless you're a Moderator, the vote metatags will always use your own votes, no matter who you put.

## Post Metatags

### Counts

You can use [ranges](#range-syntax) with all of these.

| Search | What it does |
|---|---|
| `id:100` | The post with id 100 |
| `score:100` | Posts with a score of 100 |
| `favcount:100` | Posts with 100 favorites |
| `comment_count:100` | Posts with 100 comments. Hidden comments aren't counted. |
| `tagcount:2` | Posts with 2 tags |
| `<short>tags:2` | Posts with 2 tags of a category. One of `gentags`, `arttags`, `conttags`, `copytags`, `chartags`, `spectags`, `invtags`, `metatags`, or `lortags`. |
| `change:100` | Posts with a change sequence of 100 |

### Rating

| Search | Shorthand | What it does |
|---|---|---|
| `rating:safe` | `rating:s` | Posts rated safe |
| `rating:questionable` | `rating:q` | Posts rated questionable |
| `rating:explicit` | `rating:e` | Posts rated explicit |

### File Types

Use `type:` or `filetype:` with one of `jpg`, `png`, `gif`, `webp`, `mp4`, `webm`, or `swf`.

### Size and Duration

[Ranges](#range-syntax) work here too.

| Search | What it does |
|---|---|
| `width:100` | Posts 100 pixels wide |
| `height:100` | Posts 100 pixels tall |
| `mpixels:1` | Posts with 1 megapixel |
| `ratio:4:3` | Posts with a 4:3 aspect ratio. Decimals like `ratio:1.33` also work, and are rounded to 2 digits. |
| `filesize:200KB` | Posts around 200 KB (within 5%). Accepts `KB`, `MB`, or bytes. |
| `duration:>120` | Videos and animations longer than 120 seconds. Animated GIFs, PNGs and WebPs have a duration too. |

### Status

| Search | What it does |
|---|---|
| `status:pending` | Posts waiting to be approved |
| `status:active` | Approved posts |
| `status:deleted` | Deleted posts |
| `status:flagged` | Posts flagged for deletion |
| `status:modqueue` | Pending or flagged posts |
| `status:any` / `status:all` | All posts, including deleted ones |

You can only use `status:` once per group, and `~` doesn't work with it.

### Dates

You can use [ranges](#range-syntax) with `date:`.

| Search | What it does |
|---|---|
| `date:2012-04-27` | Posts uploaded on a day. This is year-month-day, but `april/27/2012` also works. |
| `date:today` / `date:yesterday` | Posts uploaded today or yesterday |
| `date:day` / `date:week` / `date:month` / `date:year` / `date:decade` | Posts uploaded in the last day, 7 days, 30 days, 365 days, or 10 years |
| `date:5_days_ago` | Posts uploaded within the last 5 days. Also `weeks`, `months`, and `years`. |
| `date:yesterweek` / `date:yestermonth` / `date:yesteryear` | Posts uploaded last week, month, or year |
| `date:5_yesteryears_ago` | Posts uploaded 5 years ago |
| `age:<2d` | Posts uploaded less than 2 days ago |
| `age:1w..1mo` | Posts uploaded between 1 week and 1 month ago |

The units for `age:` are `s`, `mi`, `h`, `d`, `w`, `mo`, and `y`, or you can write out the full word. If you leave it off, it's days.

### Text

| Search | What it does |
|---|---|
| `source:*example.com` | Posts with a source starting with the value. Use wildcards as needed. Case-insensitive. |
| `source:none` / `source:any` | Posts with no source, or any source |
| `description:whatever` | Posts with a description containing the text |
| `note:whatever` | Posts with a note containing the text |
| `delreason:*whatever` | Deleted posts with a deletion reason starting with the value |
| `flagreason:*whatever` | Posts with a flag reason starting with the value |
| `flagnote:*whatever` | Posts with a flag note starting with the value. Staff only. |

### Parents and Children

| Search | What it does |
|---|---|
| `parent:1234` | Posts with 1234 as their parent |
| `parent:none` / `parent:any` | Posts with no parent, or any parent |
| `child:none` / `child:any` | Posts with no children, or any children |
| `ischild:true` / `hasparent:true` | Posts that are a child. Use `false` for the opposite. |
| `isparent:true` / `haschild:true` / `haschildren:true` | Posts that are a parent. Use `false` for the opposite. |

### Locks

| Search | What it does |
|---|---|
| `locked:rating` / `ratinglocked:true` | Posts with their rating locked |
| `locked:note` / `notelocked:true` | Posts with their notes locked |
| `locked:status` / `statuslocked:true` | Posts with their status locked |

For posts that aren't locked, use `-locked:<type>` or `<type>locked:false`.

### Other

| Search | What it does |
|---|---|
| `hassource:true` | Posts with a source. Use `false` for the opposite. |
| `hasdescription:true` | Posts with a description. Use `false` for the opposite. |
| `inpool:true` | Posts in a pool. Use `false` for the opposite. |
| `pending_replacements:true` | Posts with pending replacements. Use `false` for the opposite. |
| `artverified:true` | Posts uploaded by a verified artist. Use `false` for the opposite. |
| `pool:4` / `pool:fox_and_the_grapes` | Posts in a pool, by id or name. Also accepts `any` and `none`. |
| `set:17` / `set:cute_rabbits` | Posts in a set, by id or short name |
| `md5:02dd017837ba30c343cbfc38e159daf0` | The post with an MD5. Separate multiple with commas. |
| `search:name` | Posts matching one of your [saved searches](#saved-searches) |

## Range Syntax

| Search | Same as | What it does |
|---|---|---|
| `score:100` | | Exactly 100 |
| `score:25..50` | | Between 25 and 50 |
| `score:>=100` | `score:100..` | 100 or more |
| `score:>100` | `-score:<=100` | More than 100 |
| `score:<=100` | `score:..100` | 100 or less |
| `score:<100` | `-score:>=100` | Less than 100 |
| `id:100,121,144` | | Any of the values, up to 320 |

## Saved Searches

You can use one of your own [saved searches](/#/Saved%20Searches) inside of another search with `search:<name or id>`. It works like you had put the saved search in a group, so you can use `-` and `~` with it. A saved search that doesn't exist matches nothing.

`search:subscriptions` is special, and finds posts with any of your [subscribed tags](/#/Tag%20Subscriptions).

Saved searches can't have wildcards or another `search:` in them.

## Deleted Posts

You won't see deleted posts unless your search has one of these in it:

- `status:deleted`, `status:active`, `status:any`, or `status:all`
- `-status:` with any of those
- `deletedby:` or `delreason:`
- `flagger:`, `flagreason:`, or `flagnote:`
- `order:deleted`

This only turns off the default filter. Something like `status:active` still won't show you deleted posts, since that's what you asked for.
