---
name: statamic-scenarios
description: Write webship-js scenarios for a Statamic site (the flat-file CMS, its free Solo edition) of the Webship Workspace from phrases that exist — the Statamic step pack's steps by area (signing in and out of the Control Panel and a refused sign-in, entries with rich text saved as drafts and published, a field of sets read set by set, navigation, taxonomies, assets uploaded and deleted, a global changed and put back, the front end a visitor reads), the sample content they read, and the traps found on real sites. Use when writing or fixing a Statamic scenario.
---

# statamic-scenarios

Scenarios for a site built with the Statamic plugin (`bash cmd-statamic-project.sh <site> --install --add-users
--sample-data`) in a container-based workspace (DDEV by default), tested with webship-js and
`@webship-js/statamic-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in
the pack or in webship-js; a scenario names no platform, and no field type of the CMS: a field is named by its label.

## Accounts

- `Given I am a logged in user with the "administrator" user`: the super user, the one account of the free Solo
  edition (no roles, no more accounts: those are Pro features). `Given I am not logged in` is a visitor.
- The account is made by the build (`cmd-tools-add-users.sh <site> statamic`); a suite never creates or deletes one,
  and never writes a password: it signs in by the handle.

## Phrases by area

| Area | Steps |
| --- | --- |
| Session | `I am a logged in user with the "administrator" user`, `I log in with the "administrator" user`, `I log in as "…" with the password "…"`, `I am not logged in`, `I should be logged in with the "administrator" user`, `I sign out of the control panel`, `I should be signed out of the control panel`, `the control panel should refuse "administrator" with a wrong password`, `the control panel should say "Entry published"` |
| Entries | `I open the "Blog" collection`, `the collection should list the entry "…"` (`as "Draft"`, `should not list`), `I create the entry "…" in the "Blog" collection`, `I edit the entry "…"`, `I fill in the rich text field "Intro" with "…"`, `the rich text field "Intro" should contain "…"`, `I switch "Published" off` (`on`), `I save with "Save Draft"` (`"Save & Publish"`, `"Save & Unpublish"`), `I publish the entry "…"` (`unpublish`, `delete`) |
| A field of sets | `the field "Sections" should have 2 sets`, `the field "Sections" should have the set "Text block" with "Heading" reading "…"` (`should not have the set "…"`) |
| Navigation | `I open the "Main" navigation`, `the navigation should list "Home", "Topics", "The Archive", "About the Creek"`, `I add the link "…" to "/archive" to the navigation`, `I remove "…" from the navigation` |
| Taxonomies | `I open the "Topics" taxonomy`, `the taxonomy should list the term "…"` (`should not list`), `I create the term "…" in the "Topics" taxonomy`, `I delete the term "…"` |
| Assets | `I open the "Assets" asset container`, `the assets should list "donut.jpg"` (`should not list`), `I upload the asset "webship-test-image.png"`, `I delete the asset "…"` |
| Globals | `I open the "Settings" globals`, `I set the global "Site Name" to "…"`, `the global "Site Name" should read "…"` |
| Front end | `the site should show "Field notes" at "/field-notes"` (`should not show`: a draft answers 404), `the "Main navigation" menu should link "Topics" to "/topics"` (`should not link`), `the page should link to the entry "…"`, `the page title should be "…"` |

## The sample content

`--sample-data` adds the free starter kit "Starter's Creek" 2.0.0 (MIT): the Blog collection (seven entries, routed at
`/<slug>`), the Pages collection, the Topics taxonomy ("Culture & distractions", "Design & making", "Everyday
curiosities", at `/topics/<slug>`), the Main navigation ("Home", "Topics", "The Archive", "About the Creek"), the assets
(`donut.jpg`, `idea.jpg` …), the Settings globals (Site Name "Starter's Creek") and its front end. Then the field
"Sections" in the blog blueprint, a field of sets with the sets "Text block" (Heading, Body) and "Call to action"
(Label, Link), and the entry "Field notes" that holds one of each ("What the water said", "Read the archive" →
`/archive`). A suite reads them and never changes them.

## Traps found on real sites

- The save button follows the Published switch: "Save & Publish", "Save Draft" on a new entry with the switch off,
  "Save & Unpublish" on a published entry with the switch off.
- A new entry's slug comes from the title by a request to the site: the pack waits for it before the save.
- The Control Panel's messages leave after two seconds: read them with `the control panel should say`.
- A row's menu loads its actions as it opens, and each action asks to be confirmed: the pack does both.
- The Control Panel takes four sign-ins a minute from an address: sign in by the handle, which keeps the session.
- A draft answers "not found" to a visitor; the front-end steps read as a visitor, in a browser of their own.
- The sign-in page asks the browser for a passkey and logs an error a headless browser cannot avoid: it is the
  browser's, not the site's.

## Whole features

`examples/` holds three features that pass on a site built with `--install --add-users --sample-data`: entries and
drafts (`entries.feature`), the field of sets (`sets.feature`) and the site's structure (`structure.feature`).

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For a site.** Start with `ch10-authentication-authorization.md` (logins, refusals and what each role may do),
  `ch07-waiting-dynamic-content.md` (waiting on the app's own signals) and `ch26-testing-cms-applications.md`
  (content made and removed, roles, a workflow across roles).
