# DText

DText is what e621 uses to format text pretty much everywhere you can write something: comments, forum posts, wiki pages, DMails, blips, descriptions, notes, tickets, and profiles. It borrows from Textile, BBCode, MediaWiki, and Markdown.

Most of this page comes from e621's own [DText help page](https://e621.net/wiki_pages/e621:dtext).

## In the API

The API gives you raw DText in fields like `body` and `description`, not HTML. If you don't want to parse it yourself, [`POST /dtext_preview.json`](/#/DText) will turn it into HTML for you. The response also has the post data you need to show any thumbnails (`thumb #123`) in the text.

These are the maximum lengths:

| Field | Max length |
|---|---|
| Wiki pages, artist notes | 250,000 |
| Forum posts, DMails, post descriptions, user profiles | 50,000 |
| User feedback | 20,000 |
| Comments, pool descriptions | 10,000 |
| Tickets | 5,000 |
| Blips, notes | 1,000 |

## Basic Formatting

| DText | Result |
|---|---|
| `[b]Bold[/b]` | **Bold** |
| `[i]Italics[/i]` | *Italics* |
| `[s]Strikeout[/s]` | ~~Strikeout~~ |
| `[u]Underline[/u]` | Underlined text |
| `[sup]Superscript[/sup]` / `[sub]Subscript[/sub]` | Superscript / subscript |
| `[spoiler]Spoiler[/spoiler]` | Hidden until clicked |
| `` `inline code` `` | `inline code` |
| `[color=red]Red[/color]` | Colored text. Can be a color name, a hex code, or a tag category like `artist`. Privileged+ only. |

## Links

| DText | Result |
|---|---|
| `https://example.com` | Plain URLs are linked automatically |
| `<https://example.com/link_(test)>` | For URLs that end in something like `)` |
| `"A link":https://example.com` | A link with a custom title |
| `"A link":[https://example.com/link_(test)]` | Both of the above |
| `"A link":/users` | A link within e621 |
| `[[simple background]]` | A link to a wiki page |
| `[[simple background\|Some text]]` | A wiki link with a custom title |
| `[[mammal#equine]]` | A link to an anchor on a wiki page |
| `[[#anchor]]` | A link to an anchor on the current page |
| `{{mammal -cat}}` | A link to a post search |
| `post #1234` | A link to a post. Also works with `post changes`, `topic`, `forum`, `comment`, `blip`, `pool`, `set`, `takedown`, `record`, and `ticket`. |
| `thumb #1234` | A post thumbnail |

## Blocks

| DText | Result |
|---|---|
| `[quote]Text[/quote]` | A quote. Can have a color like `[color]` does, `[quote=red]`. |
| `[code]Text[/code]` | A code block |
| `h1. Header` | A header, from `h1.` to `h6.` |
| `* Item` | A list item. Use `**` for nested items. |
| `[section]Text[/section]` | A collapsed section. Use `[section=Title]` for a title, and `[section,expanded=Title]` to expand it by default. |
| `[#anchor]` | An anchor to link to. Letters, numbers, and underscores only. |
| `[include=title]` | Wiki pages only. Shows the body of another wiki page, and must be on its own line. You can have up to 5 per page. Includes within the included page are shown as links. `body` in the API will still have the raw `[include]`. |

Tables are written the same way as in HTML:

```
[table]
  [thead]
    [tr][th]Header[/th][th]Header[/th][/tr]
  [/thead]
  [tbody]
    [tr][td]Cell[/td][td]Cell[/td][/tr]
  [/tbody]
[/table]
```

There's also `ltable`, which is shorter. Cells are separated by `|`, so you can't use that character inside of one.

```
[ltable]
Header A | Header B
Cell A1  | Cell B1
[/ltable]
```

## Escaping

Put text in backticks or a `[code]` block if you don't want it to be parsed. If you need an actual backtick, put a backslash before it: `` \` ``.
