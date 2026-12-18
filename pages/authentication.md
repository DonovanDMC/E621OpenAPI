# Authentication

You can read most things on e621 without logging in. You only need to authenticate if you want to change something, or get at data that belongs to your account.

## User Agent

You have to send a `User-Agent` header with every request, logged in or not. Use the name of your project, and preferably your e621 username so there's a way to contact you if something goes wrong. For example, `MyProject/1.0 (by username on e621)`.

Don't copy a browser's user agent, you will get blocked for it. The default ones that languages and http libraries send are usually blocked too.

If you can't set headers, like in a browser, put your user agent in the `_client` query parameter instead.

## API Keys

You can create an API key from your profile, under Account > My profile > Manage API Keys. Members can have 8 keys, Privileged+ can have 15, and Staff+ can have 30.

Keys are sent using Basic auth, with your e621 username as the username and the key as the password:

```
Authorization: Basic base64(username:api_key)
```

```js
fetch("https://e621.net/posts.json?limit=10", {
  headers: {
    "Authorization": "Basic " + btoa(`${username}:${apiKey}`),
    "User-Agent": "MyProject/1.0 (by username on e621)"
  }
});
```

If you can't set headers, `login` and `api_key` also work as query or body parameters. Use the header if you have the choice.

```
https://e621.net/posts.json?login=username&api_key=your_api_key
```

API keys only work on `.json`, `.xml`, and `.atom` requests, made from an API client or with `fetch()`/`XMLHttpRequest`. If the request looks like a browser loading a page, image, or embed you'll get a `401`, even if the key is valid.

## OAuth

If you're making an app that other people log in to, e621 can act as an OAuth 2.0 and OpenID Connect provider. Registering an application is currently limited to Staff+ and users who have been given access to the OAuth applications beta.

The only supported flow is authorization code with PKCE (`S256`). Refresh tokens are supported. The rest of the configuration can be found at [`/.well-known/openid-configuration`](https://e621.net/.well-known/openid-configuration).

Access tokens are sent as `Authorization: Bearer <token>`. You need the `full` scope to use the API, as `openid`, `profile`, and `email` only work for the OpenID Connect endpoints like [`/oauth/userinfo`](/#/OpenID%20Connect). The `wrapped` scope only works for [`/wrapped/{year}.json`](/#/Wrapped), and can only be requested by applications staff have configured for it. Applications can also set a minimum user level.

## CSRF Tokens

You only need to care about these if you're using a browser session (the `_danbooru_session` cookie), like in a userscript. Every request other than GET needs a token, which you can get from the `csrf-token` meta tag.

Requests with an `Authorization` header don't need one. Requests using `login` and `api_key` don't either, unless they have a cross-site `Origin` header.

## Failures

A `401` means one of these:

- Your username, API key, or token is wrong.
- Your account is banned.
- You used an API key on something that isn't an API request (see [API Keys](#api-keys)).
- Your OAuth token doesn't have the scope the endpoint needs (`full` for almost everything), or you're below the application's minimum level.

A `403` means you're logged in but aren't allowed to do that, or that you forgot the user agent. See [Errors](/errors/) for what these look like.

If you send bad credentials the request will always fail, even if it would have worked without them.
