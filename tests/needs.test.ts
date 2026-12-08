/**
 * What this plugin needs from the workspace it is added to (the manifest's `needs`). The workspace reads them:
 * github.com/webship/workspace, core/workspace-app/PLUGINS.md.
 */
import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import path from 'path';

// Compiled, this test runs from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const manifest = JSON.parse(fs.readFileSync(path.join(PKG, 'package.json'), 'utf8')).workspacePlugin;
const read = (f: string) => fs.readFileSync(path.join(PKG, f), 'utf8');

test('the manifest says what the plugin needs: a sites folder for its commands, the Laravel plugin, and the folders of its AI items', () => {
  assert.deepStrictEqual(manifest.needs, [['dev', 'test', 'sandboxes', 'demos'], 'laravel', 'ai-agents', 'ai-skills', 'ai-commands', 'ai-prompts']);
  assert.deepStrictEqual(manifest.suggests, undefined);
  assert.deepStrictEqual(manifest.needs[0], manifest.commands.workspaces, 'the alternatives are the folders the commands go to');
  for (const kind of ['agents', 'skills', 'commands', 'prompts']) assert.ok(manifest.ai[kind].length > 0, `it ships ${kind}, which is why it needs the folder they are placed in`);
  assert.match(read('README.md'), /^## What it needs$/m, 'and the README says so');
});

test('the manifest says in one line what the plugin is, for the Settings row', () => {
  assert.match(manifest.summary, /^A builder for Statamic sites .{20,}/);
  assert.ok(manifest.summary.length <= 160, 'the row shows at most 160 characters');
  assert.strictEqual(manifest.settingsFile, undefined, 'it has nothing to configure');
});

test('it needs the Laravel plugin, whose Artisan, .env and project type it builds on, and says so', () => {
  const functions = read('scripts/functions/fun-statamic.sh');
  assert.match(functions, /declare -f laravel_artisan/, 'the builder says so when the Laravel plugin is missing');
  assert.match(functions, /--project-type=laravel/, 'a site is a project of the Laravel plugin\'s type');
  assert.match(functions, /cmd-tools-laravel-artisan\.sh/, 'Artisan is the Laravel plugin\'s tool');
  assert.match(read('README.md'), /@webship\.co\/workspace-laravel/, 'the README names it');
});
