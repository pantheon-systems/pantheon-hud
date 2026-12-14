# End-to-end tests

Playwright BDD tests built on [cms-bdd](https://github.com/pantheon-systems/cms-bdd). They run
against a Pantheon multidev with the plugin deployed, not a local WordPress.

| Path | What it holds |
|---|---|
| `features/` | Gherkin scenarios |
| `steps/` | Plugin-specific step definitions. Generic browser steps come from cms-bdd |
| `auth.setup.ts` | Logs in once and saves the session |

cms-bdd's steps are loaded from `node_modules/cms-bdd/dist/steps` by `playwright.config.ts`. Define a
step here only if cms-bdd lacks it, and never with the same text as a shared step: playwright-bdd
fails on duplicates.

## Running it

```bash
cp .env.example .env   # fill in WP_URL, WP_USER, WP_PASSWORD
npm ci
npx playwright install --with-deps chrome
npm test
```

`npx playwright show-report` opens the last run.

In CI, `bin/e2e-prepare.sh` creates the multidev, deploys the plugin,
and exports `WP_URL`; `bin/e2e-cleanup.sh` deletes it.

## Updating cms-bdd

`package.json` pins a cms-bdd release tag (not a branch or bare commit). cms-bdd is not published
to a registry and Dependabot does not raise PRs for git dependencies, so bumping is manual:

```bash
npm install "cms-bdd@git+https://github.com/pantheon-systems/cms-bdd.git#<release-tag>"
```

Use that explicit URL, not the `github:owner/repo` shorthand. npm can still write the
`resolved` entry in `package-lock.json` as `git+ssh://`, which makes every install authenticate
over SSH. Change it back to `git+https://` by hand before committing.

Commit `package.json` and `package-lock.json` together.

`@playwright/test`, `playwright` and `playwright-bdd` are peer dependencies of cms-bdd. They stay
declared here because the config and steps import them directly, but their ranges mirror cms-bdd's
(`^1.60.0` and `^9.0.0`); when a cms-bdd release raises a peer range, raise the matching range here.
`allure-playwright` is also a peer, but nothing in this repo imports it, so npm installs it
automatically.
