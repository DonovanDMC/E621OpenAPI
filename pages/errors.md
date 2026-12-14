# Errors and Rate Limits

## Rate Limits

You can't make more than 2 requests per second. This is a hard limit and not something to aim for, if you're running into it you should slow down. Going over it gets you a `503`.

If you're logged in, there's also a limit on how many non-GET requests you can make per minute. It's 60 for Members, 90 for Privileged+, and 120 for Former Staff+. The `X-Api-Limit` header on those responses tells you how many you have left, and you'll get a `429` when you run out.

Some endpoints, like IQDB queries and DText previews, have lower limits of their own. Those also return a `429`, and are mentioned in the endpoint's description.

If you get a `429` or `503`, wait a bit before trying again.

## Error Formats

Most errors look like this:

```json
{
  "success": false,
  "message": "You cannot go beyond page 750. Please narrow your search terms.",
  "code": null
}
```

`code` is only set for unexpected errors. If you're reporting one, include it.

These ones are different:

| Status | Body |
|---|---|
| `403` | `{"success": false, "reason": "Access Denied"}`, sometimes with more detail in the reason, like `Access Denied: Must be logged in` |
| `404` | `{"success": false, "reason": "not found"}` |
| `422` | `{"errors": {"field": ["is invalid"]}}`, if validation failed when creating or updating something |
| `412` | Uploads, see [`POST /uploads.json`](/#/Uploads) |

Don't assume an error is always JSON. Cloudflare's errors (520 and up) and some `503`s are HTML.

## Status Codes

| Status | Meaning |
|---|---|
| `200` | Success |
| `201` | Created |
| `204` | Success, but there's no response body. You'll see this a lot for updates and deletes. |
| `400` | Something is wrong with the request, or the feature isn't available |
| `401` | Authentication failed, see [Authentication](/authentication/#failures) |
| `403` | You aren't allowed to do that, or you didn't send a user agent |
| `404` | Not found |
| `405` | Wrong method for that URL. If you're using POST, PATCH, or PUT, try one of the others. |
| `406` | That format isn't supported. Most endpoints only have `.json` and HTML. |
| `410` | Invalid page, usually because you went past page 750. See [Pagination](/pagination/). |
| `412` | An upload was invalid or a duplicate |
| `413` | The request was too large |
| `422` | Invalid input. You'll also get this if a search is too complex, has too many tags, or times out, or if your GET parameters are over 16 KB. |
| `429` | Rate limited |
| `500` | Something broke on e621's end, or the database timed out |
| `502` | Cloudflare couldn't reach e621 |
| `503` | Rate limited, or e621 is down |
| `520`, `522`, `524`, `525` | Cloudflare had some other problem connecting to e621 |
