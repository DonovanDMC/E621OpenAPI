# Tag Categories

Every tag belongs to a category. The API returns it as a number in `category`, which you can look up here.

## Categories

| Id | Name | Short | What it's for |
|---|---|---|---|
| 0 | General | `gen` | Anything that doesn't fit in the others |
| 1 | Artist | `art` | The artist who made the post |
| 2 | Contributor | `cont` | People who contributed to the post, like voice actors or commissioners |
| 3 | Copyright | `copy` | The franchise or series a post is from |
| 4 | Character | `char` | Named characters |
| 5 | Species | `spec` | The species of characters |
| 6 | Invalid | `inv` | Tags that shouldn't be used |
| 7 | Meta | `meta` | Information about the post itself, like its resolution or format |
| 8 | Lore | `lor` | Things about the characters that you can't tell from the image. These all end in `_(lore)`. |

## Changing Categories

Members can change the category of any tag with fewer than 100 posts using [`PATCH /tags/{id}.json`](/#/Tags). Past that, or if the tag is locked, you have to be an Admin. Invalid, Meta, and Lore can only be used by Admins, and they're also the only ones who can create lore tags.

You can also set the category while tagging a post by putting it before the tag, like `species:wolf` or `char:some_character`. This is meant for new tags. It only works on existing ones if you're Staff+, and the tag is unlocked with fewer than 100 posts.

Changes are logged in [tag type versions](/#/Tag%20Type%20Versions).

## Searching

To get the tags in a category, use `search[category]` on [`GET /tags.json`](/#/Tags).

When searching for posts, you can filter by how many tags of a category they have (`spectags:>2`), or sort by it (`order:species_tags`). See [Search Syntax](/searching/#counts).
