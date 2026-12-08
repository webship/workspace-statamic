#!/usr/bin/env bash

# Statamic for the Webship Workspace: build a site of the flat-file CMS (its free Solo edition) on the Laravel stack,
# add its default account, give it the sample content its step pack is proven on, and wire that step pack into the
# testing setup.
#
# Placed by `plugins.sh --install statamic` in core/scripts/plugins/statamic/functions/, where bootstrap sources it
# with the core's own functions and the Laravel plugin's: this plugin needs @webship.co/workspace-laravel. A site is a
# project of the DDEV type `laravel`; Artisan and the .env of the app go through that plugin (laravel_artisan,
# laravel_dotenv_set). Everything runs in the project's container (`ddev composer …`, `ddev exec …`, `ddev npm …`),
# never on the host.
#
# The edition: the free Solo edition only. The builder never writes a licence key, turns Pro off
# (STATAMIC_PRO_ENABLED=false) and signs in to no account of the vendor. Solo has one account and no roles: the
# builder makes exactly one super user.
#
# The project: SQLite, file sessions and cache, so no database container (`--omit-containers=db`). The builder writes
# the plugin's claim, .ddev/config.statamic.yaml (a DDEV config overlay that keeps Pro off in the web container's
# environment too), so the dashboard knows a Statamic site from a plain Laravel app: its Tests menu hands the core's
# tools this plugin's list of test users.
#
# Its CLI is `php please` in the web container, through the plugin's tool:
#   bash cmd-tools-statamic-please.sh <site> --run "stache:warm"
# and Artisan through the Laravel plugin's: bash cmd-tools-laravel-artisan.sh <site> --run "about".
#
# Four names are the ones the core's tools look for:
#   set_statamic_users          the default account                 (cmd-tools-add-users.sh <project> statamic)
#   add_statamic_users          create it through the CMS           (the same tool, and --add-users of the builder)
#   cancel_statamic_users       delete it                           (cmd-tools-cancel-users.sh <project> statamic)
#   testing_configure_statamic  the step pack in the testing stack  (cmd-tools-testing.sh <project>)

# The step pack a site is tested with, and the release line it is required at.
readonly STATAMIC_STEPS_PACKAGE='@webship-js/statamic-steps';
readonly STATAMIC_STEPS_VERSION='^2.0.0';

# The releases the builder installs, the ones the step pack is proven on: the skeleton, the CMS, the framework under
# it, and the free starter kit (MIT) of the sample content.
readonly STATAMIC_SKELETON='6.5.5';
readonly STATAMIC_CMS='6.44.2';
readonly STATAMIC_FRAMEWORK='13.45.0';
readonly STATAMIC_KIT='statamic/starter-kit-starters-creek';
readonly STATAMIC_KIT_VERSION='2.0.0';

# The default account, the one a scenario logs in as. Solo has one account and no roles: a super user. Accounts are
# configuration, created once on the site; a test suite never creates or deletes one. The CMS signs in with the
# e-mail address.
function set_statamic_users() {
  users=(administrator);
  user_administrator_name='administrator' ;
  user_administrator_mail='administrator@example.com' ;
  user_administrator_password='dD.123123ddd' ;
  user_administrator_role='super' ;
}

# The runtime of the project in this folder, or of a new build (--runtime, else the workspace's setting, else DDEV).
# A core without the runtime layer has DDEV only.
function statamic_runtime() {
  if declare -f runtime_of > /dev/null ; then runtime_of ; else echo 'ddev' ; fi
}

# The address of the site in this folder. Asked after `ddev config`.
function statamic_url() {
  if [ "$(statamic_runtime)" != 'ddev' ] && declare -f rt_url > /dev/null ; then rt_url ; return ; fi
  echo "https://${PROJECT_NAME}.ddev.site" ;
}

# Artisan in the site of this folder, through the Laravel plugin.
function statamic_artisan() {
  if declare -f laravel_artisan > /dev/null ; then laravel_artisan "$@" ; else ddev artisan "$@" ; fi
}

# Set keys of a .env file, through the Laravel plugin.
function statamic_dotenv_set() {
  if declare -f laravel_dotenv_set > /dev/null ; then laravel_dotenv_set "$@" ; else ddev dotenv set "$@" ; fi
}

# Is this folder a Statamic site of this plugin? A project the plugin claims (.ddev/config.statamic.yaml on DDEV, the
# claim of the x-webship block elsewhere) with statamic/cms in its Composer packages.
function statamic_is_project() {
  local project_path="$1";
  if declare -f rt_is_platform > /dev/null ; then
    rt_is_platform "${project_path}" statamic || return 1 ;
  else
    [ -f "${project_path}/.ddev/config.statamic.yaml" ] || return 1 ;
  fi
  grep -q '"statamic/cms"' "${project_path}/composer.json" 2>/dev/null ;
}

# Go to the project a tool was asked about, or say why not.
function statamic_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! statamic_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Statamic site of this plugin: a project it claims (.ddev/config.statamic.yaml) with statamic/cms in its composer.json." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# The plugin's site script in the project (webship/statamic-site.php), fresh from the plugin: it works through the
# CMS's own PHP API and reads its answers (a password among them) on stdin.
function statamic_refresh_script() {
  mkdir -p webship && cp "${WORKSPACE_SCRIPTS}/plugins/statamic/statamic-site.php" webship/statamic-site.php ;
}

# The site script in the web container, with what is piped in on its stdin.
function statamic_site() {
  ddev exec "php webship/statamic-site.php $1" ;
}

# The plugin's claim on a DDEV project: a DDEV config overlay named after the plugin. It keeps Pro off in the web
# container's environment as well as in .env.
function statamic_write_claim() {
  mkdir -p .ddev && cat > .ddev/config.statamic.yaml <<'YAMLEOF'
# Written by the Webship Workspace's Statamic plugin: this project is a Statamic site (the free Solo edition). The
# dashboard reads this file as the plugin's claim. Pro stays off; no licence key is set.
web_environment:
  - STATAMIC_PRO_ENABLED=false
  - STATAMIC_LICENSE_KEY=
YAMLEOF
}

# Write an account through the site script: one line "name|e-mail|password" on stdin, as JSON to the script.
function statamic_write_account() {
  python3 -c 'import json, sys
name, mail, password = sys.stdin.read().rstrip("\n").split("|", 2)
print(json.dumps({"email": mail, "name": name, "password": password}))' | statamic_site user ;
}

# The sample content the step pack is proven on: the free starter kit (its blog, pages, topics, navigation, assets,
# globals and front end), the field of sets "Sections" in the blog blueprint, and the entry "Field notes" that fills
# it. The kit's install clears the site's content first, accounts included: the builder writes the account after.
function statamic_sample_data() {
  ddev exec "php please starter-kit:install ${STATAMIC_KIT}:${STATAMIC_KIT_VERSION} --without-user --clear-site --no-interaction" < /dev/null || return 1 ;
  ddev npm install --no-audit --no-fund < /dev/null || return 1 ;
  ddev npm run build < /dev/null || return 1 ;
  statamic_refresh_script || return 1 ;
  statamic_site replicator < /dev/null || return 1 ;
  statamic_site sample < /dev/null || return 1 ;
}

# Build a site from nothing: the skeleton and the CMS at the releases above, the free Solo edition on SQLite; with
# --install the workspace account is its super user; with --add-users the default account is (Solo has one); with
# --sample-data the starter kit's content, the field of sets and its sample entry.
function statamic_build() {
  trim_project_name ;
  local base_url runtime ;
  local php_version="${PHP_VERSION:-${site_php_version:-8.4}}" ;

  if ! declare -f laravel_artisan > /dev/null ; then
    echo "The Statamic plugin builds on the Laravel plugin, which is not installed here:" ;
    echo "  bash core/scripts/plugins.sh --install laravel" ;
    exit 1 ;
  fi
  runtime="$(cd "${WORKSPACE_ROOT}/${doc_name}" && statamic_runtime)" ;
  if [ "${RUNTIME:-_none_}" != '_none_' ] && [ "${RUNTIME}" != "${runtime}" ] ; then
    echo "--runtime ${RUNTIME} needs a Webship Workspace with the container runtimes: update the workspace, or build on DDEV." ;
    exit 1 ;
  fi
  if [ "${runtime}" != 'ddev' ] ; then
    echo "Statamic builds on DDEV for now (--runtime ddev), not on ${runtime}: that runtime is not proven for it yet. Nothing was changed." ;
    exit 1 ;
  fi
  if [ "${SAMPLE_DATA}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--sample-data needs --install." ;
    exit 1 ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;
  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd ${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME} || exit 1 ;

  # SQLite, file sessions and cache: no database container.
  ddev config --project-type=laravel --docroot=public --project-name=${PROJECT_NAME} \
    --nodejs-version=$(ddev_nodejs_version) --php-version=${php_version} --omit-containers=db --auto < /dev/null || exit 1 ;
  statamic_write_claim || exit 1 ;
  base_url="$(statamic_url)" ;
  ddev_up start -y || exit 1 ;

  echo "The skeleton ${STATAMIC_SKELETON}, with the CMS ${STATAMIC_CMS} on the framework ${STATAMIC_FRAMEWORK}." ;
  ddev composer create-project "statamic/statamic:${STATAMIC_SKELETON}" --no-install --no-scripts --no-interaction < /dev/null \
    || { echo "The skeleton could not be downloaded." ; exit 1 ; } ;
  ddev composer require "statamic/cms:${STATAMIC_CMS}" "laravel/framework:${STATAMIC_FRAMEWORK}" --no-update --no-interaction < /dev/null || exit 1 ;
  [ -f .env ] || cp .env.example .env ;
  touch database/database.sqlite ;
  ddev composer install --no-interaction --no-progress < /dev/null || { echo "composer install failed." ; exit 1 ; } ;
  statamic_artisan key:generate --ansi < /dev/null > /dev/null || exit 1 ;
  # The free Solo edition: no licence key, Pro off. SQLite, file sessions and cache.
  statamic_dotenv_set .env --app-url="${base_url}" --statamic-license-key= --statamic-pro-enabled=false --db-connection=sqlite \
    --session-driver=file --cache-store=file --queue-connection=sync --mail-from-address=webship@example.com < /dev/null > /dev/null || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    if [ "${SAMPLE_DATA}" == 'yes' ] ; then
      echo "The starter kit ${STATAMIC_KIT} ${STATAMIC_KIT_VERSION} (MIT), the field of sets and the sample entry." ;
      statamic_sample_data || { echo "The sample content could not be added." ; exit 1 ; } ;
    fi
    statamic_refresh_script || exit 1 ;
    if [ "${ADD_USERS}" == 'yes' ] ; then
      set_statamic_users ;
      add_statamic_users ;
      cd ${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME} || exit 1 ;
    else
      # The workspace account is the one account of the Solo edition, a super user.
      printf '%s|%s|%s\n' "${account_name}" "${account_mail}" "${account_pass}" | statamic_write_account > /dev/null \
        || { echo "The workspace account could not be written." ; exit 1 ; } ;
    fi
  else
    [ "${ADD_USERS}" == 'yes' ] && echo "--add-users needs --install." ;
  fi
  if [ "${PRODUCTION}" == 'yes' ] ; then
    statamic_dotenv_set .env --app-env=production --app-debug=false < /dev/null > /dev/null ;
  fi
  ddev exec "php please stache:refresh && php artisan optimize:clear" < /dev/null > /dev/null 2>&1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "${doc_name} ${PROJECT_NAME} has been installed: the CMS $(ddev composer show statamic/cms 2>/dev/null < /dev/null | awk '$1 == "versions" {print $NF}'), the free Solo edition$( [ "${SAMPLE_DATA}" == 'yes' ] && echo ', with the sample content')." ;
    if [ "${ADD_USERS}" == 'yes' ] ; then
      echo "Go to ${base_url}/cp and log in as ${user_administrator_mail}" ;
    else
      echo "Go to ${base_url}/cp and log in as ${account_mail}" ;
    fi
  else
    echo "${doc_name} ${PROJECT_NAME} is ready, with no account yet: bash cmd-tools-add-users.sh ${PROJECT_NAME} statamic" ;
    echo "Go to ${base_url}" ;
  fi

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch /cp ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Create the default account through the CMS (the site script, the password on its stdin). An account that is
# already there gets its name and password back. The list is loaded by the caller (set_statamic_users).
function add_statamic_users() {
  statamic_enter_project || return 1 ;
  statamic_refresh_script || return 1 ;
  local user user_name user_mail user_password ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name"; user_mail="user_${user}_mail"; user_password="user_${user}_password";

    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo "      User mail: ${!user_mail}";
    echo "  User password: ${!user_password}";
    echo "      User role: super user";
    echo " ================================================================= ";

    printf '%s|%s|%s\n' "${!user_name}" "${!user_mail}" "${!user_password}" | statamic_write_account || return 1 ;
  done
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Delete the default account.
function cancel_statamic_users() {
  statamic_enter_project || return 1 ;
  statamic_refresh_script || return 1 ;
  local user user_name user_mail ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name"; user_mail="user_${user}_mail";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo " ================================================================= ";
    python3 -c 'import json, sys; print(json.dumps({"email": sys.argv[1]}))' "${!user_mail}" | statamic_site delete-user ;
  done
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The plugin's tool: `php please` in the web container, and what the site holds.
function statamic_please_tool() {
  trim_project_name ;
  statamic_enter_project || exit 1 ;
  if [ -n "${RUN}" ] ; then
    ddev exec "php please ${RUN}" < /dev/null ;
    exit $? ;
  fi
  if [ "${COUNTS}" == 'yes' ] ; then
    statamic_refresh_script || exit 1 ;
    statamic_site counts < /dev/null ;
    exit $? ;
  fi
  ddev exec "php please --version" < /dev/null ;
}

# The step pack in the testing stack of a Statamic site. The core's testing_configure calls this in the project folder
# once webship-js is scaffolded and before the dependencies are installed; for a project that is not one it changes
# nothing.
#
# A site is a project of the DDEV type `laravel`, so the Laravel plugin's hook runs on it too, and before this one (the
# core calls the hooks in the order of their names). That hook adds the Laravel step pack, its users registry (the
# starter kits' accounts) and a first feature for a starter-kit app: none of them fits a Statamic site. This hook takes
# them out again, each only when it is the Laravel hook's own, unchanged: the step pack's line and dependency, the
# registry of its accounts, its feature. Then it adds this plugin's. Every part is skipped when it is already there,
# so a second run adds what the first missed and never resets a suite.
function testing_configure_statamic() {
  local project_path="$1";
  statamic_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Statamic: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Statamic step pack (${STATAMIC_STEPS_PACKAGE} ${STATAMIC_STEPS_VERSION}).";
  set_statamic_users ;
  local registry="" user user_mail user_password ;
  for user in "${users[@]}" ; do
    user_mail="user_${user}_mail"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_mail}|${!user_password}"$'\n' ;
  done

  python3 - "${project_path}" "${STATAMIC_STEPS_PACKAGE}" "${STATAMIC_STEPS_VERSION}" 'CMS' "${registry}" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry = sys.argv[1:6]
laravel_pack = '@webship-js/laravel-steps'

# package.json: the pack as a dev dependency, at the release line this plugin was proven on; the Laravel step pack
# out (the Laravel plugin's hook adds it to every project of the type laravel).
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
changed = False
for key in ('devDependencies', 'dependencies'):
    if laravel_pack in pkg.get(key, {}):
        del pkg[key][laravel_pack]
        changed = True
        print('  package.json: %s out (a Statamic site is tested with its own pack)' % laravel_pack)
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    changed = True
    print('  package.json: %s %s' % (pack, version))
if changed:
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

# The Laravel step pack's line out, and this pack's in, after webship-js's own.
src = re.sub(r"^[ \t]*'node_modules/%s/tests/step-definitions/\*\*/\*\.js',[^\n]*\n" % re.escape(laravel_pack), '', src, flags=re.M)
if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    anchor = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if anchor:
        src = src[:anchor.end()] + '\n' + anchor.group(1) + line + src[anchor.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

# The Laravel hook's users registry (the starter kits' accounts, LARAVEL_<HANDLE>_*), as it wrote it: out.
laravel_users = re.compile(r"^[ \t]*// The users registry: a handle a scenario reads, mapped to an account of this app \(the default\n[ \t]*// accounts: cmd-tools-add-users\.sh\)\. Override one with LARAVEL_<HANDLE>_EMAIL and LARAVEL_<HANDLE>_PASSWORD\.\n[ \t]*users: \{\n(?:[ \t]*[a-z0-9_]+: \{ email: process\.env\.LARAVEL_[A-Z0-9_]+_EMAIL[^\n]*\n)+[ \t]*\},\n", re.M)
if laravel_users.search(src):
    src = laravel_users.sub('', src, count=1)
    print("  cucumber.js: the Laravel plugin's users registry out")

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        src = src[:default.end()] + '\n' + pad + "// Work in progress and the assertions that must fail stay out of a normal run.\n" \
            + pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail'," + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*cpPath:", src, re.M):
    additions += [
        pad + "// The address of the Control Panel, and the account that removes what a scenario made and puts back a global.",
        pad + "cpPath: '/cp',",
        pad + "manager: 'administrator',",
    ]
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to the account of this site (the default account:",
        pad + "// cmd-tools-add-users.sh <project> statamic). Override it with %s_<HANDLE>_EMAIL and %s_<HANDLE>_PASSWORD." % (prefix, prefix),
        pad + "users: {",
    ]
    for handle, email, password in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { email: process.env.%s_EMAIL || '%s', password: process.env.%s_PASSWORD || '%s' }," % (handle, env, email, env, password))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if not re.search(r"Resident credentials", src):
    js = re.search(r"^([ \t]*)javascript:[ \t]*\{", src, re.M)
    if not js:
        additions += [
            pad + "// The browser's own complaints, not the site's: the sign-in page asks for a passkey a headless browser cannot",
            pad + "// give, and the Control Panel answers 409 once after a sign-in and reloads itself.",
            pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: 'Resident credentials|status of 409' },",
        ]
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# A site's package.json says "type": "module" (Vite's convention): cucumber.js becomes an ES module that exports the
# same default profile, and tests/ gets a package.json that keeps it CommonJS (the Laravel plugin's hook does the
# same; whichever runs first does it).
if pkg.get('type') == 'module':
    if re.search(r"^module\.exports\s*=\s*\{", src, re.M) and not re.search(r"^export default ", src, re.M):
        src = re.sub(r"^module\.exports\s*=\s*\{", "// The app's package.json says \"type\": \"module\": this file is an ES module, the profiles stay as they were.\nconst config = {", src, count=1, flags=re.M)
        src = src.rstrip() + '\n\nexport default config.default;\n'
        print('  cucumber.js: an ES module (the package.json of the app says "type": "module")')
    import os
    tests_pkg = project + '/tests/package.json'
    if not os.path.exists(tests_pkg):
        os.makedirs(project + '/tests', exist_ok=True)
        open(tests_pkg, 'w').write(json.dumps({'type': 'commonjs'}, indent=2) + '\n')
        print('  tests/package.json: the step definitions under tests/ stay CommonJS')

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature for the site, as the project's site.feature: in place of the Laravel hook's starter-kit feature
  # when that one is there unchanged, and never over a feature of the project's own.
  local feature="${WORKSPACE_SCRIPTS}/plugins/statamic/site.feature" laravel_feature="${WORKSPACE_SCRIPTS}/plugins/laravel/site.feature" ;
  local target="${project_path}/tests/features/site.feature" ;
  if [ -f "${target}" ] && [ -f "${laravel_feature}" ] && cmp -s "${target}" "${laravel_feature}" ; then
    rm -f "${target}" && echo "  tests/features/site.feature: the Laravel plugin's starter-kit feature out" ;
  fi
  if [ -f "${feature}" ] && [ ! -f "${target}" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${target}" \
      && echo "  tests/features/site.feature: a first feature for the site" ;
  fi

  # The scenarios log in as the default account: make sure the site has it.
  ( add_statamic_users > /dev/null ) && echo "  the site's default account is there (${users[*]})" ;
}
