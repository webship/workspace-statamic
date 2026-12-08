#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of a Statamic site of this folder.')
parser.add_argument('-r', '--run',
                    default="",
                    help='A command of the CLI to run in the web container. Example: --run "stache:warm"')
parser.add_argument('-c', '--counts',
                    action='store_true',
                    default=False,
                    help='Say what the site holds, as JSON: entries, terms, assets, navigation, globals and users.')
ARGEOF
