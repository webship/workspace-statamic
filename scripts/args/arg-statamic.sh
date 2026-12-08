#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, and its name on DDEV (its host name too).')
parser.add_argument('--runtime',
                    dest='RUNTIME',
                    default="_none_",
                    choices=['ddev', 'docker', 'podman', 'kubernetes', 'lando', 'docksal'],
                    help='The container runtime to build on. Statamic is proven on ddev (the default) for now; the builder says so for the others and changes nothing.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Make the super user of the site (the free Solo edition has one account): the workspace account, or with --add-users the default account.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default account the super user: the account the test scenarios log in as.')
parser.add_argument('-s', '--sample-data',
                    action='store_true',
                    default=False,
                    help='With --install, add the free starter kit (its blog, pages, topics, navigation, assets, globals and front end), a field of sets in the blog blueprint and a sample entry that fills it: the content the step pack is proven on.')
parser.add_argument('-p', '--production',
                    action='store_true',
                    default=False,
                    help='Run the site as a live site runs: APP_ENV=production and APP_DEBUG=false.')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the Control Panel in a browser when it is ready.')
parser.add_argument('--php-version',
                    default="8.4",
                    choices=['8.5', '8.4', '8.3'],
                    help='PHP version for the project container. Example: --php-version 8.5 [default %(default)s]')
ARGEOF
