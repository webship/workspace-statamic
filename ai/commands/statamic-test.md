---
description: Test a Statamic site of the Webship Workspace with webship-js and the Statamic step pack — set the testing stack up when it is missing, match every step, run the suite (or one feature, or one tag) in the site's container, and report what passed and why anything failed.
argument-hint: '<site> [tests/features/<name>.feature | @tag]'
---

# /statamic-test

Test the Statamic site named in: `$ARGUMENTS`

`$ARGUMENTS` stands for what was typed after the command. An AI CLI that does not fill it in reads the same from the
request: the name of the site, then, if anything, one feature path or one tag.

The first word is the site (its folder name in a sites folder of the workspace). What follows, if anything, narrows
the run: a path that starts with `tests/features/` is one feature (or one folder of features), a word that starts
with `@` is a tag expression. With nothing after the site, the whole suite runs. With no site at all, stop and ask for
one: list the candidates with `ls -d ~/workspace/*/*/.ddev/config.statamic.yaml`.

The workspace is container-based (DDEV by default) and everything below runs in the project's containers through the
workspace's own command. Never run `npx cucumber-js`, `npx playwright` or `node` on the host for a site.

## 1. Find the site

```bash
ls -d ~/workspace/*/<site>/.ddev/config.statamic.yaml
```

Work from that sites folder (`cd ~/workspace/<folder>`). A site built without `--install --add-users --sample-data`
has no default account and no sample content to test: say so, and name the command
(`bash cmd-statamic-project.sh <site> --install --add-users --sample-data`, or `bash cmd-tools-add-users.sh <site>
statamic` for the account alone).

## 2. Set the testing stack up, when it is missing

```bash
ls <site>/cucumber.js || bash cmd-tools-testing.sh <site>
```

The setup adds the step pack, the users registry (`administrator`), the address of the Control Panel, the managing
account, and a first feature, `tests/features/site.feature`.

## 3. Match every step, then run

```bash
bash cmd-tools-statamic-please.sh <site> --counts                           # what the site holds before the run
bash cmd-tools-testing.sh <site> --dry-run                                  # every step matched, nothing run
bash cmd-tools-testing.sh <site> --run                                      # the whole suite
bash cmd-tools-testing.sh <site> --run --path tests/features/site.feature   # one feature
bash cmd-tools-testing.sh <site> --run --tags @critical                     # one tag
bash cmd-tools-statamic-please.sh <site> --counts                           # and after: the same
```

## 4. Report

The scenarios and steps that passed and failed, then for each failure: the step, its message and hint, the
screenshot the run kept, and what it means (a defect of the site, or a scenario to fix). A run that was stopped half
way can leave an entry, a term, an asset or a navigation link it added, or a changed global: compare the counts and
name what is left. A suite never creates an account, never writes a password into a feature file, and never writes a
platform name into a step phrase. For writing or fixing scenarios, use the `statamic-scenarios` skill or hand over to
the `statamic-tester` agent; for changing the site, to `statamic-site-builder`.

Before you write or change a scenario, or read a failed run, read the book *Automated Functional Testing Recipes* (its
`README.md`, then the matching chapter): `.claude/automated-functional-testing-recipes/` in the project,
`~/.claude/automated-functional-testing-recipes/`, or
https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
