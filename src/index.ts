/**
 * Statamic for Webship Workspace: a platform plugin that builds on the Laravel plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/statamic/ (with the PHP script the builder runs in
 * the web container through the CMS's own PHP API, and the first feature of a site's testing setup), and its AI items
 * (ai/ in this package) in the folder of their kind. It needs the Laravel plugin (the manifest's `needs`): a site is a
 * project of the DDEV type `laravel`, and Artisan and the app's .env go through that plugin. What register() adds is
 * what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/** The plugin's name: a site is a laravel project the plugin claims (.ddev/config.statamic.yaml), with statamic/cms in its composer.json. */
export const PLATFORM = 'statamic';

/** The plugin this one builds on: the project type, Artisan and the app's .env. */
export const BASE = 'laravel';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-statamic-project.sh', 'cmd-tools-statamic-please.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['statamic-site-builder', 'statamic-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['statamic-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['statamic-test'];

/** The prompt the installer places in the AI Prompts folder: a whole launch command for a new session. */
export const PROMPTS = ['statamic-build-and-test'];

/** What the assistant is told about Statamic sites in this workspace. */
export function assistantContext(): string {
  return [
    'Statamic (a plugin, @webship.co/workspace-statamic, which needs the Laravel plugin), the flat-file CMS: a site is built with',
    '`bash cmd-statamic-project.sh <name> --install --add-users --sample-data` from a sites folder (dev, test, sandboxes, demos):',
    'the skeleton 6.5.5 with the CMS 6.44.2 on Laravel 13.45.0, the releases the plugin pins, as the free Solo edition (no licence key, Pro off),',
    'on SQLite with no database container, on DDEV at https://<name>.ddev.site; its Control Panel is at /cp.',
    'Solo has one account and no roles: `--install` makes the workspace account its super user, or with `--add-users` the default account administrator@example.com.',
    '`--sample-data` adds the free starter kit "Starter\'s Creek" 2.0.0 (MIT: its blog, pages, topics, navigation, assets, Settings globals and front end), a field of sets "Sections" in the blog blueprint and the entry "Field notes" that fills it.',
    '`--production` runs it as a live site runs.',
    'Its CLI: `bash cmd-tools-statamic-please.sh <name> --run "<please command>"` (stache:warm, stache:refresh), `--counts` says what the site holds;',
    'Artisan through the Laravel plugin\'s tool: `bash cmd-tools-laravel-artisan.sh <name> --run "about"`.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Statamic step pack (in place of the Laravel one); `--run` runs the suite.',
    `For Statamic sites hand over to the agent \`${AGENTS[0]}\`, for testing one to \`${AGENTS[1]}\`.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompt ${PROMPTS.map((a) => `\`${a}\``).join(', ')} in ai-prompts/.`,
    'Never enter a licence key or turn on Pro; never run php, composer, npm or please on the host for a project.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  if (typeof api.addAssistantContext === 'function') api.addAssistantContext(assistantContext);
}
