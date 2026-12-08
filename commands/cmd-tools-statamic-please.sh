#!/usr/bin/env bash

# Installed by the Statamic plugin (plugins.sh --install statamic); __WORKSPACE__ is the workspace it was installed into.
#
# The CLI of a Statamic site of this folder: `php please <command>` in its web container (--run), or what the site
# holds (--counts: entries, terms, assets, navigation, globals, users). With no option it says the CMS's version.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

ARGPARSE_DESCRIPTION="Run the CLI of a Statamic site in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/statamic/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/statamic/args/arg-statamic-please.sh || exit 1 ;

shift $#;

statamic_please_tool ;
