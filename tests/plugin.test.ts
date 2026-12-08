import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';

import { register, assistantContext, PLATFORM, BASE, COMMANDS, AGENTS } from '../src/index';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const read = (f: string) => fs.readFileSync(path.join(PKG, f), 'utf8');
const manifest = JSON.parse(read('package.json')).workspacePlugin;
const FUNCTIONS = path.join(PKG, 'scripts', 'functions', 'fun-statamic.sh');

test('the manifest names the platform, and every file it names ships', () => {
  assert.strictEqual(manifest.name, PLATFORM);
  const named = [...manifest.commands.files, ...manifest.scripts.functions, ...manifest.scripts.args, ...manifest.scripts.machine,
    ...manifest.ai.agents, ...manifest.ai.skills, ...manifest.ai.commands, ...manifest.ai.prompts, ...manifest.features];
  for (const f of named) assert.ok(fs.existsSync(path.join(PKG, f)), `${f} is in the package`);
  assert.deepStrictEqual(manifest.commands.files.map((f: string) => path.basename(f)), COMMANDS);
  assert.deepStrictEqual(manifest.ai.agents.map((f: string) => path.basename(f, '.md')), AGENTS);
  assert.deepStrictEqual(manifest.commands.types, ['sites'], 'the commands go to sites folders only');
  assert.ok(manifest.needs.includes(BASE), `it needs the plugin it builds on, ${BASE}`);
  const files: string[] = JSON.parse(read('package.json')).files;
  for (const f of named) assert.ok(files.includes(f.split('/')[0]), `${f} is published with the package`);
});

test('the machine files land beside the functions, under the names the functions read', () => {
  const functions = read('scripts/functions/fun-statamic.sh');
  for (const f of manifest.scripts.machine) {
    assert.ok(functions.includes(`\${WORKSPACE_SCRIPTS}/plugins/statamic/${path.basename(f)}`), `the functions read ${path.basename(f)} where the installer puts it`);
  }
});

test('every command finds the workspace by itself, names its folder, and sources its args from where the installer puts them', () => {
  for (const f of manifest.commands.files) {
    const src = read(f);
    assert.match(src, /^#!\/usr\/bin\/env bash/, `${f} is a bash script`);
    assert.match(src, /WORKSPACE_SCRIPTS="\$\{WORKSPACE_SCRIPTS:-\$\(cd "\$\(dirname "\$\{BASH_SOURCE\[0\]\}"\)\/\.\.\/core\/scripts" && pwd\)\}"/, `${f} locates the tooling from its own path`);
    assert.match(src, /workspace\.__WORKSPACE__\.settings\.yml/, `${f} loads the settings of the folder it is installed into`);
    assert.match(src, /source \$\{WORKSPACE_SCRIPTS\}\/plugins\/statamic\/args\/arg-[a-z-]+\.sh \|\| exit 1 ;/, `${f} reads its arguments from the plugin's args`);
    const last = src.trim().split('\n').pop() as string;
    assert.match(read('scripts/functions/fun-statamic.sh'), new RegExp(`^function ${last.replace(/ ;$/, '')}\\(\\)`, 'm'), `${f} ends by calling a function the plugin defines`);
  }
  assert.match(read('commands/cmd-statamic-project.sh'), /^# workspace-name: Statamic/m, 'the builder carries the name the Build list shows');
});

test('the help of each command asks for nothing and changes nothing', () => {
  const args = read('scripts/args/arg-statamic.sh');
  for (const flag of ['--install', '--add-users', '--sample-data', '--production', '--launch', '--php-version', '--runtime']) {
    assert.match(args, new RegExp(`'${flag}'`), `the builder has ${flag}`);
  }
  for (const f of manifest.scripts.args) {
    const src = read(f);
    assert.strictEqual((src.match(/parser\.add_argument\(/g) || []).length, (src.match(/help=/g) || []).length, `${f}: every option says what it does`);
    // The dashboard's Build form reads a help in single quotes: one in double quotes is drawn without its text.
    assert.doesNotMatch(src, /help="/, `${f}: every help is in single quotes, as the Build form reads it`);
    for (const help of src.match(/help='[^']*'\)/g) || []) assert.match(help, /'\)$/, 'no help is cut short by an apostrophe');
  }
});

test('every shell script parses', () => {
  for (const f of [...manifest.commands.files, ...manifest.scripts.functions, ...manifest.scripts.args]) {
    const r = spawnSync('bash', ['-n', path.join(PKG, f)], { encoding: 'utf8' });
    assert.strictEqual(r.status, 0, `${f}: ${r.stderr}`);
  }
});

test('the functions carry the names the core\'s tools look for, pin the releases, keep to the free edition and write no database settings', () => {
  const src = read('scripts/functions/fun-statamic.sh');
  for (const fn of ['set_statamic_users', 'add_statamic_users', 'cancel_statamic_users', 'testing_configure_statamic', 'statamic_build', 'statamic_is_project', 'statamic_please_tool']) {
    assert.match(src, new RegExp(`^function ${fn}\\(\\) \\{`, 'm'), `${fn} is defined`);
  }
  assert.doesNotMatch(src, /^function laravel_[a-z_]+\(\)/m, 'the Laravel plugin\'s functions are used, not redefined');
  assert.match(src, /STATAMIC_SKELETON='6\.5\.5'/);
  assert.match(src, /STATAMIC_CMS='6\.44\.2'/);
  assert.match(src, /STATAMIC_KIT_VERSION='2\.0\.0'/);
  assert.match(src, /--statamic-pro-enabled=false/, 'Pro stays off');
  assert.match(src, /--statamic-license-key= /, 'no licence key');
  assert.match(src, /--omit-containers=db/, 'SQLite: no database container');
  assert.match(src, /--nodejs-version=\$\(ddev_nodejs_version\)/, 'the build runs the Node.js of the workspace rule');
  assert.match(src, /config\.statamic\.yaml/, 'the plugin claims its projects');
  assert.doesNotMatch(src, /DB_(HOST|NAME|DATABASE|USER|USERNAME|PASSWORD)=/, 'no database settings');
  assert.doesNotMatch(src, /statamic\.com\/(account|login)|STATAMIC_LICENSE_KEY=[A-Za-z0-9]/, 'no licence and no account of the vendor');
  assert.doesNotMatch(src, /ddev stop -y/, 'ddev stop takes no -y');
});

test('the default account is one super user, signed in by its e-mail address', () => {
  const r = spawnSync('bash', ['-c', `source "${FUNCTIONS}" ; set_statamic_users ; echo "\${users[*]}|$user_administrator_mail|$user_administrator_role"`], { encoding: 'utf8' });
  assert.strictEqual(r.stdout.trim(), 'administrator|administrator@example.com|super');
});

// The cucumber.js webship-js scaffolds, after the Laravel plugin's hook ran on it (a Statamic site is a laravel project).
const AFTER_LARAVEL = `module.exports = {
  default: {
    tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail and not @maintenance and not @debug-page',
    requireModule: ['ts-node/register'],
    require: [
      'node_modules/webship-js/tests/step-definitions/**/*.js',          // Webship-js core step definitions.
      'node_modules/@webship-js/laravel-steps/tests/step-definitions/**/*.js',
      'tests/step-definitions/**/*.js',                                  // Your custom step definitions.
    ],
    paths: ['tests/features/**/*.feature'],
    worldParameters: {
      // The users registry: a handle a scenario reads, mapped to an account of this app (the default
      // accounts: cmd-tools-add-users.sh). Override one with LARAVEL_<HANDLE>_EMAIL and LARAVEL_<HANDLE>_PASSWORD.
      users: {
        member: { email: process.env.LARAVEL_MEMBER_EMAIL || 'member@example.com', password: process.env.LARAVEL_MEMBER_PASSWORD || 'dD.123123ddd', name: 'member' },
        unverified: { email: process.env.LARAVEL_UNVERIFIED_EMAIL || 'unverified@example.com', password: process.env.LARAVEL_UNVERIFIED_PASSWORD || 'dD.123123ddd', name: 'unverified' },
      },
      launchUrl: process.env.LAUNCH_URL || 'http://localhost:8080',
    },
  },
};
`;

test('the testing hook takes the Laravel hook\'s pack, registry and feature out, and puts the Statamic pack\'s in, once', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'statamic-plugin-'));
  try {
    const scripts = path.join(root, 'core', 'scripts');
    fs.mkdirSync(path.join(scripts, 'plugins', 'statamic'), { recursive: true });
    fs.mkdirSync(path.join(scripts, 'plugins', 'laravel'), { recursive: true });
    fs.copyFileSync(path.join(PKG, 'testing', 'site.feature'), path.join(scripts, 'plugins', 'statamic', 'site.feature'));
    fs.writeFileSync(path.join(scripts, 'plugins', 'laravel', 'site.feature'), 'Feature: a starter-kit app\n');
    const dir = path.join(root, 'dev', 'site1');
    fs.mkdirSync(path.join(dir, '.ddev'), { recursive: true });
    fs.mkdirSync(path.join(dir, 'tests', 'features'), { recursive: true });
    fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), 'name: site1\ntype: laravel\ndocroot: public\n');
    fs.writeFileSync(path.join(dir, '.ddev', 'config.statamic.yaml'), 'web_environment: []\n');
    fs.writeFileSync(path.join(dir, 'composer.json'), JSON.stringify({ require: { 'statamic/cms': '6.44.2' } }));
    fs.writeFileSync(path.join(dir, 'cucumber.js'), AFTER_LARAVEL);
    fs.writeFileSync(path.join(dir, 'tests', 'features', 'site.feature'), 'Feature: a starter-kit app\n');
    fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'site1', type: 'module', devDependencies: { 'webship-js': '^2.0.20', '@webship-js/laravel-steps': '^2.0.0' } }, null, 2));
    // The account is added through the site's container: here a stand-in that says what it would do.
    const run = () => spawnSync('bash', ['-c', `source "${FUNCTIONS}" ; add_statamic_users() { return 0 ; } ; testing_configure_statamic "${dir}"`], { encoding: 'utf8', env: { ...process.env, WORKSPACE_SCRIPTS: scripts } });
    const first = run();
    assert.strictEqual(first.status, 0, first.stderr + first.stdout);
    const cucumber = fs.readFileSync(path.join(dir, 'cucumber.js'), 'utf8');
    const pkg = JSON.parse(fs.readFileSync(path.join(dir, 'package.json'), 'utf8'));
    assert.ok(!cucumber.includes('laravel-steps'), 'the Laravel step pack is out of cucumber.js');
    assert.ok(cucumber.includes("'node_modules/@webship-js/statamic-steps/tests/step-definitions/**/*.js',"), 'the Statamic pack is in');
    assert.ok(!cucumber.includes('LARAVEL_MEMBER'), 'the Laravel registry is out');
    assert.match(cucumber, /administrator: \{ email: process\.env\.CMS_ADMINISTRATOR_EMAIL \|\| 'administrator@example\.com'/, 'the registry of the site');
    assert.match(cucumber, /cpPath: '\/cp',/);
    assert.match(cucumber, /ignore: 'Resident credentials\|status of 409'/, 'the browser\'s own complaints are named');
    assert.match(cucumber, /^export default config\.default;$/m, 'an ES module, as the app\'s package.json says');
    assert.strictEqual(pkg.devDependencies['@webship-js/laravel-steps'], undefined);
    assert.strictEqual(pkg.devDependencies['@webship-js/statamic-steps'], '^2.0.0');
    assert.strictEqual(fs.readFileSync(path.join(dir, 'tests', 'features', 'site.feature'), 'utf8'), read('testing/site.feature'), 'the site\'s first feature in place of the starter-kit one');
    assert.ok(fs.existsSync(path.join(dir, 'tests', 'package.json')), 'tests/ stays CommonJS');
    // A second run changes nothing.
    const second = run();
    assert.strictEqual(second.status, 0);
    assert.strictEqual(fs.readFileSync(path.join(dir, 'cucumber.js'), 'utf8'), cucumber, 'a second run leaves cucumber.js as it was');
    // A project that is not a Statamic site is left alone.
    fs.rmSync(path.join(dir, '.ddev', 'config.statamic.yaml'));
    fs.writeFileSync(path.join(dir, 'cucumber.js'), AFTER_LARAVEL);
    assert.strictEqual(run().status, 0);
    assert.strictEqual(fs.readFileSync(path.join(dir, 'cucumber.js'), 'utf8'), AFTER_LARAVEL, 'a plain Laravel app keeps the Laravel pack');
  } finally {
    fs.rmSync(root, { recursive: true, force: true });
  }
});

test('each agent is a definition the AI Agents folder can list: named after its file, described, on the fable model', () => {
  const tester = read('ai/agents/statamic-tester.md');
  assert.match(tester, /Never create or delete an account in a suite/);
  assert.match(tester, /No platform name in a step phrase/);
  assert.match(tester, /in a browser first/);
});

test('register() adds the assistant context and nothing else', () => {
  const calls: string[] = [];
  const api: any = { name: 'statamic', addAssistantContext: (fn: () => string) => calls.push(fn()) };
  register(api);
  assert.strictEqual(calls.length, 1);
  assert.strictEqual(calls[0], assistantContext());
  for (const c of COMMANDS) assert.ok(calls[0].includes(c), `the assistant is told about ${c}`);
  for (const a of AGENTS) assert.ok(calls[0].includes(a), `the assistant is told about ${a}`);
  assert.ok(calls[0].includes('cmd-tools-laravel-artisan.sh'), 'and about the Artisan tool');
});

test('the docs say container-based, name only what ships, and carry no personal value', () => {
  const docs = ['README.md', ...manifest.ai.agents, 'scripts/functions/fun-statamic.sh'];
  for (const f of docs) {
    const src = read(f);
    assert.doesNotMatch(src, /DDEV-only/i, `${f}: the workspace is container-based, DDEV by default`);
    assert.doesNotMatch(src, /\/home\/(?!YOUR_USER)[a-z]/, `${f} carries no personal path`);
    const mails = src.match(/[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[a-z]{2,}/g) || [];
    for (const m of mails) assert.match(m, /@example\.(com|org)$/, `${f}: ${m} is not an example address`);
  }
  for (const c of COMMANDS) assert.ok(read('README.md').includes(c), `the README lists ${c}`);
});
