#!/usr/bin/env bash

# workspace-name: Statamic (flat-file CMS on Laravel, free Solo edition)

# Installed by the Statamic plugin (plugins.sh --install statamic); __WORKSPACE__ is the workspace it was installed into.
#
# Build a site of the flat-file CMS in a container, on DDEV at https://<name>.ddev.site: its skeleton and the CMS at
# the releases the plugin pins, the free Solo edition (no licence key, Pro off) on SQLite, with no database container.
# With --install its super user is the workspace account (or, with --add-users, the default account: Solo has one);
# with --sample-data the free starter kit's content and front end, a field of sets in the blog blueprint and a sample
# entry that fills it. Its CLI is `php please`, through bash cmd-tools-statamic-please.sh <name> --run "<command>".

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="statamic";
distribution_title="Statamic";
distribution_webroot="public";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} site (the free Solo edition) in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/statamic/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/statamic/args/arg-statamic.sh || exit 1 ;

shift $#;

statamic_build ;
