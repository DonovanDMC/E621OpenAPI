# Post Files

## File URLs

Files are named after the MD5 of the original. The two folders before the name are the first four characters of the MD5, so `f3590a...` is in `f3/59`.

| File | URL |
|---|---|
| Original | `https://static1.e621.net/data/f3/59/f3590a911a687c67c74fb4665a9635d3.webm` |
| Preview | `https://static1.e621.net/data/preview/f3/59/f3590a911a687c67c74fb4665a9635d3.jpg` |
| Sample | `https://static1.e621.net/data/sample/f3/59/f3590a911a687c67c74fb4665a9635d3.jpg` |
| Video sample | `https://static1.e621.net/data/sample/f3/59/f3590a911a687c67c74fb4665a9635d3_480p.mp4` |
| MP4 variant | `https://static1.e621.net/data/sample/f3/59/f3590a911a687c67c74fb4665a9635d3_alt.mp4` |

Previews are the thumbnails you see when searching, and are at most 256 pixels on each side. Samples are smaller versions of large images, 850 pixels wide. Videos have one too, for the poster image. Both come in `.jpg` and `.webp`.

Not every post has these. Flash posts don't have a preview, and samples only exist if `files.meta.has_sample` is true (`sample.has` in the legacy format).

The API already gives you all of these URLs, so use those if you can. The format could change at some point.

## Formats

There are currently two formats for posts. The default one puts everything to do with files under `files`:

```json
{
  "files": {
    "meta": { "md5": "f3590a...", "ext": "webm", "size": 216387, "duration": 3.953, "has_sample": true },
    "original": { "width": 640, "height": 640, "url": "..." },
    "preview": { "width": 256, "height": 256, "jpg": "...", "webp": "..." },
    "sample": { "width": 850, "height": 850, "jpg": "...", "webp": "..." },
    "video": { "has": true, "original": { ... }, "variants": { ... }, "samples": { ... } }
  }
}
```

You can change which fields are returned with the `mode` parameter. If you're only showing thumbnails, `mode=thumbnail` returns a much smaller object without any nesting (`file_url`, `preview_url`, `sample_url`, `duration`, and so on).

The legacy format splits them into `file`, `preview`, and `sample`. You can still get it with `v1=true`, but it's deprecated and will be removed, so don't use it for anything new. `mode` doesn't do anything here.

```json
{
  "file": { "width": 640, "height": 640, "ext": "webm", "size": 216387, "md5": "f3590a...", "url": "..." },
  "preview": { "width": 256, "height": 256, "url": "...", "alt": "..." },
  "sample": { "has": true, "width": 850, "height": 850, "url": "...", "alt": "...", "alternates": { ... } }
}
```

## Video Files

Videos are converted to a few other formats and sizes. These are in `files.video`, or `sample.alternates` in the legacy format:

| Key | What it is |
|---|---|
| `original` | The original file |
| `variants.mp4` / `variants.webm` | The full resolution video converted to the other format |
| `samples.720p` / `samples.480p` | Smaller MP4 versions. These only exist if the original is larger. |

They all have a `url`, `width`, `height`, `size`, `fps`, and `codec`. If you just need something that will play anywhere, use the `mp4` variant, or one of the samples if the connection is slow.

## Hidden Files

Sometimes you'll get a post where the file URLs are `null`. This happens if:

- The post is deleted, and you aren't staff.
- The post is only visible to logged in users, and you aren't logged in.
- You're using safe mode or e926.net, and the post isn't rated safe.

You still get the rest of the post, including the MD5, so make sure to check for this. Making the URL yourself won't get you the file for a deleted post, as those are moved somewhere protected.
