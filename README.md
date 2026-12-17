# @webship.co/workspace-statamic

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-statamic) · [GitHub](https://github.com/webship/workspace-statamic) · [Issues](https://github.com/webship/workspace-statamic/issues) · [Changelog](https://github.com/webship/workspace-statamic/blob/1.0.x/CHANGELOG.md) · [Docs](https://webship.co/docs/webship-workspace/1.0.x/plugins/statamic) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Statamic, the flat-file CMS built on Laravel, for the [Webship Workspace](https://github.com/webship/workspace),
container-based (DDEV by default). Only its free **Solo** edition: the plugin writes no licence key, keeps Pro off and
signs in to no account of the vendor. The plugin brings:

- **a builder**, `cmd-statamic-project.sh`: a real site, the skeleton 6.5.5 with the CMS 6.44.2 on Laravel 13.45.0
  (the releases the plugin pins), on SQLite with no database container, its one super user, and sample content: the
  free starter kit "Starter's Creek" 2.0.0 (MIT), a field of sets in the blog blueprint and a sample entry that fills
  it;
- **a tool**, `cmd-tools-statamic-please.sh`: the CMS's CLI (`php please`) in the web container, and what a site holds;
- **the step pack** [`@webship-js/statamic-steps`](https://github.com/webship/statamic-steps) wired into the
  workspace's testing setup, with a first feature for a site;
- **AI items** in their folders: two agents, a skill, a command and a prompt.

## Install

From the workspace's root, the same steps as Settings → Plugins:

```bash
bash core/scripts/plugins.sh --require @webship.co/workspace-statamic --with-needs
bash core/scripts/plugins.sh --activate statamic --with-needs
bash core/scripts/plugins.sh --install statamic --with-needs
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require statamic --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The plugin has nothing to configure.

## What it needs

- The Laravel plugin, [`@webship.co/workspace-laravel`](https://github.com/webship/workspace-laravel): a site is a
  project of its type, `laravel`, and Artisan goes through its tool (`cmd-tools-laravel-artisan.sh`). `--with-needs`
  adds it.
- A sites folder: one of the `dev`, `test`, `sandboxes` or `demos` plugins. The commands are placed there.
- The AI folders `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`, where its AI items land.
- A container runtime: DDEV (the default). Docker Compose, Podman, Kubernetes, Lando and Docksal are not proven for it
  yet: asked for one, the builder says so and changes nothing.
- Downloads with each build: the skeleton and its Composer packages, the starter kit and its npm packages.

## Build a site

```bash
cd ~/workspace/sandboxes                      # or dev, test, demos
bash cmd-statamic-project.sh cmssite --install --add-users --sample-data
```

The site answers at `https://cmssite.ddev.site`, its Control Panel at `/cp`. It is a DDEV project of the type
`laravel` (nginx, PHP 8.4) with no database container: the CMS keeps its content in files, and the app uses SQLite,
file sessions and cache. The builder writes `.ddev/config.statamic.yaml`, the plugin's claim on the project: the
dashboard then knows a Statamic site from a plain Laravel app, and its Tests menu offers this plugin's test account. The
file is a DDEV config overlay that keeps Pro off in the web container's environment too.

| Flag | What it does |
| --- | --- |
| `--install` | The site's one super user: the workspace account, or with `--add-users` the default account |
| `--add-users` | With `--install`: the default account is the super user |
| `--sample-data` | With `--install`: the starter kit's content and front end, the field of sets and its sample entry |
| `--production` | `APP_ENV=production`, `APP_DEBUG=false` |
| `--php-version 8.4` | The PHP of the web container (8.3, 8.4 or 8.5) |
| `--runtime ddev` | The container runtime: DDEV, the only one proven for now |
| `--launch` | Open the Control Panel when it is ready |

A project of the same name is deleted first.

### The default account

| Account | E-mail address | Access |
| --- | --- | --- |
| `administrator` | `administrator@example.com` | the super user |

Solo has one account and no roles (roles, permissions, revisions and more accounts are Pro features), so the builder
makes one super user: the workspace account with `--install`, or the default account with `--add-users`. It signs in
with its e-mail address and the workspace's shared test password. The row's Tests menu, `bash cmd-tools-add-users.sh
cmssite statamic` and `bash cmd-tools-cancel-users.sh cmssite statamic` add and delete it. The account is written by
the plugin's site script, in the web container, through the CMS's own PHP API, with the password on the script's
input, never on a command line.

### The sample content

`--sample-data` installs the free starter kit `statamic/starter-kit-starters-creek` 2.0.0 (MIT): a blog of seven
entries, the pages, the topics, the main navigation, the assets, the Settings globals and the front end, built with the
kit's own npm scripts. Then the field "Sections" in the blog blueprint, a field of sets with the sets "Text block"
(Heading, Body) and "Call to action" (Label, Link), and the entry "Field notes" that holds one of each.

## The tool

```bash
bash cmd-tools-statamic-please.sh cmssite                          # the CMS's version
bash cmd-tools-statamic-please.sh cmssite --counts                 # entries, terms, assets, navigation, globals, users
bash cmd-tools-statamic-please.sh cmssite --run "stache:warm"      # a command of its CLI, in the web container
bash cmd-tools-laravel-artisan.sh cmssite --run "about"            # Artisan, through the Laravel plugin
```

## Testing a site

```bash
bash cmd-tools-testing.sh cmssite                                       # webship-js and the step pack
bash cmd-tools-testing.sh cmssite --run --path tests/features/site.feature
bash cmd-tools-testing.sh cmssite --run                                 # the whole suite
```

The testing setup adds the step pack, the users registry (`administrator`), the address of the Control Panel and the
account that removes what a scenario made, and places a first feature, `tests/features/site.feature`. A site is a
project of the type `laravel`, so the Laravel plugin's testing hook runs on it first and adds its own step pack, its
accounts and a starter-kit feature; this plugin's hook takes those out again (only when they are that hook's own,
unchanged) and puts the Statamic pack's in.

## AI items

| Kind | Item | What it is for |
| --- | --- | --- |
| Agent | `statamic-site-builder` | Build, look after and remove Statamic sites |
| Agent | `statamic-tester` | Test a site with webship-js and the step pack |
| Skill | `statamic-scenarios` | The pack's phrases by area, the sample content, the traps, three whole features |
| Command | `statamic-test` | `/statamic-test <site> [feature or tag]`: set the stack up, run, report |
| Prompt | `statamic-build-and-test` | Build a site with its account and sample content, then prove it with its first feature |

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.

## Users and roles

The accounts the plugin makes on a site, the ones a scenario signs in as, each with a real role of Statamic (the build makes them with its own tools).

| User | Role in Statamic | What they can do |
| --- | --- | --- |
| `administrator` | super user (free Core edition, one admin account) | Everything |

Roles as Statamic documents them: https://statamic.dev/licensing

## License

ISC, see [LICENSE](LICENSE). The plugin builds the CMS from its own packages; it holds none of its code.

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.
