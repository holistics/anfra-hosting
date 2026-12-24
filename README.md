# anfra-hosting

The Docker image to self-host an [anfra](https://github.com/holistics/anfra) project behind a login page, `ghcr.io/holistics/anfra-hosting`, and the files a project needs to use it.

Follow the guide for your host at [anfra.ai/docs/self-host](https://anfra.ai/docs/self-host).

## Add it to your project

From your project's folder, run:

```bash
curl -fsSL -O https://raw.githubusercontent.com/holistics/anfra-hosting/main/Dockerfile \
  -O https://raw.githubusercontent.com/holistics/anfra-hosting/main/.dockerignore
git add Dockerfile .dockerignore
git commit -m "Add Dockerfile"
git push
```

On Heroku, download `heroku.yml` too. Then deploy on your host, and set `LOGIN_USERS` to add a login.

## Settings

The login turns on when you set `LOGIN_USERS`, or Google or GitHub sign-in. With neither, anfra starts without a login and warns in its logs. A login setting that is there but wrong stops the container, and its logs say what to fix.

| Env Var | Purpose |
| --- | --- |
| `LOGIN_USERS` | Who can sign in, as `name:password` pairs separated by commas. Leave it out, with no Google or GitHub sign-in, when your own proxy controls access, such as Tailscale or Cloudflare Access. |
| `ANFRA_DATA_SOURCES` | The contents of your `.anfra/data_sources.yml`. A file mounted at `/etc/secrets/data_sources.yml` wins over it. Without either, anfra uses the project's `.anfra/data_sources.yml.example`. |
| `ANFRA_RESTRICT_TO` | What people and agents can query. `using-data-app-datasets` (default): only the datasets your Data Apps list. From anfra 0.27.0, each Data App lists the datasets it uses in its `<head>`: `<meta name="anfra-datasets" content="sales orders">`. A Data App without this line can't query anything, so add it before you move to 0.27.0 or later, and check with `anfra validate`. `using-datasets`: any dataset. Both refuse SQL queries, and anything that deletes or overwrites. `none`: no limit, including SQL on your data sources. The Data Apps' datasets are read at startup, so restart the container when a Data App starts using another dataset, also with `ANFRA_PROJECT_REPO`. Needs anfra 0.26.0 or later. |
| `PUBLIC_URL` | The address people open. Render, Fly.io, Railway and Azure set it for you. |
| `LOGIN_GOOGLE_CLIENT_ID`, `LOGIN_GOOGLE_CLIENT_SECRET`, `LOGIN_GITHUB_CLIENT_ID`, `LOGIN_GITHUB_CLIENT_SECRET`, `LOGIN_ALLOWED_EMAILS` | Sign-in with Google or GitHub accounts |
| `LOGIN_TITLE` | The title on the login page. Default: `anfra`. |
| `LOGIN_BACKGROUND` | The login page's background: `paper` (default), `ink`, or the URL of your own image |
| `PORT` | The port to listen on. Default: `8080`. |
| `ANFRA_PROJECT_REPO`, `ANFRA_PROJECT_TOKEN`, `ANFRA_PROJECT_BRANCH`, `ANFRA_PROJECT_PATH`, `ANFRA_PROJECT_SYNC_SECONDS` | Serve a project from a git repo instead of the one copied into the image, and pull its new commits every minute |

See [Authentication](https://anfra.ai/docs/self-host/authentication) for each sign-in option.

## What's in here

| Path | What it is |
| --- | --- |
| `Dockerfile` | The 2 lines a project needs: the image, plus the project copied in |
| `.dockerignore` | Keeps database credentials out of the image |
| `heroku.yml` | Heroku's build config |
| `image/` | The image's source: its `Dockerfile`, `start.sh`, and the login page backgrounds |
| `test/` | `smoke-test.sh`, and the sample project it deploys |
| `.github/workflows/follow-anfra.yml` | Publishes the image for each new anfra release |
| `.github/workflows/smoke-test.yml` | Runs `smoke-test.sh` on each pull request |

## Change the image

1. Edit `image/`.
2. Check it: `test/smoke-test.sh`, or `DOCKER=podman test/smoke-test.sh`. It builds the image and checks sign-in, a coding agent over MCP, a query, what `ANFRA_RESTRICT_TO` allows, no login when nothing is set, Google and GitHub sign-in, and the error messages.
3. Publish it, with a GitHub token that has `write:packages`:

   ```bash
   docker build -t ghcr.io/holistics/anfra-hosting:0.29.0 image
   docker push ghcr.io/holistics/anfra-hosting:0.29.0
   ```

The tag is the anfra version the image is built on.

## New anfra releases

The [Follow anfra releases](.github/workflows/follow-anfra.yml) workflow runs once a day. When anfra has a new release, it moves the files to that version, runs the smoke test, publishes the image for amd64 and arm64, and then commits the new version. If the smoke test fails, nothing is published, and the failed run shows why. To check right away, run it from the **Actions** tab.
