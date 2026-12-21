import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const cucumberBin = path.join(process.cwd(), 'node_modules', '@cucumber', 'cucumber', 'bin', 'cucumber.js');
const configFile = path.join('triage', 'cucumber.triage.cjs');

export interface RunOptions {
  args: string[];          // feature paths, --tags, ... exactly as you'd pass to cucumber
  messagesFile: string;    // where to write the Cucumber message stream (ndjson)
  profile?: 'default' | 'rerun';
  quiet?: boolean;
}

/** Runs Cucumber and resolves with its exit code. Never rejects on test failures. */
export function runCucumber(opts: RunOptions): Promise<number> {
  fs.mkdirSync(path.dirname(opts.messagesFile), { recursive: true });
  const args = [
    cucumberBin,
    '--config', configFile,
    '--profile', opts.profile ?? 'default',
    '--format', `message:${opts.messagesFile}`,
    ...opts.args,
  ];
  return new Promise((resolve, reject) => {
    const child = spawn(process.execPath, args, {
      stdio: opts.quiet ? ['ignore', 'ignore', 'inherit'] : 'inherit',
      env: process.env,
    });
    child.on('error', reject);
    child.on('close', (code) => resolve(code ?? 1));
  });
}
