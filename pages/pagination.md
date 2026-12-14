# Pagination

Anything that returns a list can be paged through with the `page` and `limit` parameters.

## Limit

You can request up to 320 results at a time. If you don't set a limit you'll get 75, except for posts, where it's whatever "posts per page" is set to in your account settings.

Post searches also have a [`limit:` metatag](/searching/#sorting) which does the same thing.

## Page Numbers

`page=1` is the first page, `page=2` is the second, and so on up to 750. Going past that returns a `410`. A few endpoints cut you off sooner, like post versions, which stop after the first 10,000 results.

If something is created or deleted while you're going through pages, everything after it moves. This means you can see the same thing twice, or miss something entirely.

## Before and After

You can also page using an id, with `a` for after or `b` for before:

| Value | What it does |
|---|---|
| `page=a1000` | The results right after id 1000 (1001, 1002, ...) |
| `page=b1000` | The results right before id 1000 (999, 998, ...) |

The 750 page limit doesn't apply to these, and they're a lot easier on the server. The catch is that you can't pick the order. Results always have the highest id first (even with `a`), and anything like an `order:` metatag is ignored.

## Iterating Everything

If you want every result for a search, start with a request that doesn't have `page` set. Take the lowest id you got back, request `page=b<id>`, and keep doing that until nothing is returned.

If you'll be coming back for new results later, save the highest id you've seen. You can then do the same thing in the other direction with `page=a<id>`, using the highest id from each response.

Please don't do this to get every post or tag on the site, use the [DB Exports](/db-exports/) for that.
