import fs from 'node:fs';
import path from 'node:path';
import type { HistoryStats, ScenarioAttempt } from './types.mjs';

const KEEP = 20;

/**
 * Pass/fail history per scenario across triage runs (P = passed, F = failed).
 * Kept in .triage/history.json so it survives `report/` being cleaned. In CI, cache or
 * restore this file between builds - flakiness only shows up across several runs.
 */
export class History {
  private data: Record<string, string> = {};

  constructor(private file = path.join(process.cwd(), '.triage', 'history.json')) {
    try { this.data = JSON.parse(fs.readFileSync(file, 'utf8')); } catch { this.data = {}; }
  }

  stats(key: string): HistoryStats | undefined {
    const recent = this.data[key];
    if (!recent) return undefined;
    let flips = 0;
    for (let i = 1; i < recent.length; i++) if (recent[i] !== recent[i - 1]) flips++;
    return { runs: recent.length, failures: [...recent].filter((c) => c === 'F').length, flips, recent };
  }

  record(attempts: ScenarioAttempt[]): void {
    for (const a of attempts) {
      if (a.status !== 'PASSED' && a.status !== 'FAILED') continue;
      this.data[a.key] = ((this.data[a.key] ?? '') + (a.status === 'PASSED' ? 'P' : 'F')).slice(-KEEP);
    }
  }

  save(): void {
    fs.mkdirSync(path.dirname(this.file), { recursive: true });
    fs.writeFileSync(this.file, JSON.stringify(this.data, null, 2));
  }
}
