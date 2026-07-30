# Putting The Book on Gitea

This repository lives on GitHub, but nothing about it is GitHub-specific — it is
a handful of static HTML, CSS and JavaScript files. Moving it to a
[Gitea](https://about.gitea.com/) instance, or keeping a copy on one, takes one
command.

## One-time setup

1. **Make an access token.** On your Gitea instance, go to
   `Settings → Applications → Generate New Token`
   (`<your-gitea-url>/user/settings/applications`). Give it the
   **`write:repository`** scope. Copy the token — Gitea only shows it once.

2. **Set the four environment variables** the script needs:

   ```bash
   export GITEA_URL=https://gitea.example.com   # your instance, no trailing path
   export GITEA_OWNER=yourname                  # your user or organisation
   export GITEA_TOKEN=xxxxxxxxxxxxxxxx          # the token from step 1
   ```

   `GITEA_REPO` defaults to `the-book`; set it if you want a different name.

## Push everything

```bash
scripts/gitea-push.sh
```

That will:

- create `yourname/the-book` on your Gitea instance if it does not exist yet,
- push **every local branch**, not just the one you have checked out,
- push **every tag**.

To see exactly what it would do without changing anything:

```bash
DRY_RUN=1 scripts/gitea-push.sh
```

### Useful variations

| Goal | Command |
|---|---|
| Create the repo as private | `GITEA_PRIVATE=true scripts/gitea-push.sh` |
| Push under an organisation | `GITEA_OWNER=my-org scripts/gitea-push.sh` |
| Name the remote something else | `GITEA_REMOTE=upstream scripts/gitea-push.sh` |

## Keeping GitHub and Gitea in sync

The script adds a normal git remote called `gitea`, so after the first run you
can push to both by hand:

```bash
git push origin main
git push gitea main
```

If you would rather Gitea keep itself up to date, use its built-in mirroring
instead of running this script repeatedly:
`New Migration → GitHub`, tick **This repository will be a mirror**, and Gitea
will pull from GitHub on a schedule. Note that a mirrored repository is
read-only on the Gitea side.

## A note on the token

The script passes your token to git as an `Authorization` header rather than
embedding it in the remote URL. That means the token never ends up written into
`.git/config`, where it would be easy to leak by sharing the repository or a
screenshot. Keep it out of shell history too — prefer a password manager or a
`.env` file that git ignores over typing it inline.

## Hosting the site from Gitea

Gitea has no equivalent of GitHub Pages built in, so nothing in this repository
tries to configure one. The pages are plain static files, so any static host
will serve them as-is — point it at the repository root and open `index.html`.
