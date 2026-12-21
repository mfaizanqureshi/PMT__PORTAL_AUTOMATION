import fs from 'fs';
import path from 'path';
import percCodes from '../fixtures/percCodes.json';
import arTypes from '../fixtures/arTypes.json';
import arCodes from '../fixtures/arCodes.json';

const trackerPath = path.join(__dirname, 'codeTracker.json');

export class CodeManager {
  // In-memory cache for the term code copied by the first payment-plan scenario in a
  // shared browser session, so later scenarios in the same run can skip re-fetching it
  // via Configuration -> Term Codes tab.
  static lastTermCode?: string;

  static getRandomArCombination(): { arType: string; arCode: string } {
    const arType = arTypes[Math.floor(Math.random() * arTypes.length)];
    const arCode = arCodes[Math.floor(Math.random() * arCodes.length)];

    return { arType, arCode };
  }

  // Keeps picking a random combination until it differs from the one to avoid
  // (e.g. so the late fee AR type/code isn't identical to the setup fee/returned charge one).
  static getRandomArCombinationExcluding(excludeArType: string, excludeArCode: string): { arType: string; arCode: string } {
    let combo = this.getRandomArCombination();
    while (combo.arType === excludeArType && combo.arCode === excludeArCode) {
      combo = this.getRandomArCombination();
    }
    return combo;
  }

  // Field enforces 0.01-100, so default the range to 1-100 (whole numbers only).
  static getRandomPercentage(min: number = 1, max: number = 100): number {
    return Math.floor(Math.random() * (max - min + 1)) + min;
  }

  static getNextPercCode(): string {
    const data = JSON.parse(fs.readFileSync(trackerPath, 'utf8'));
    
    // ✅ Safely fallback to 0 if undefined, preserving index 0 ('BUCOL')
    const currentIndex = data.percCodeIndex ?? 0;

    // Pick code at current index (loops back to 0 after reaching end)
    const selectedCode = percCodes[currentIndex % percCodes.length];

    // Advance tracker index by 1 for next execution
    data.percCodeIndex = currentIndex + 1;
    fs.writeFileSync(trackerPath, JSON.stringify(data, null, 2));

    return selectedCode;
  }

  static getNextPlanDetails() {
    const data = JSON.parse(fs.readFileSync(trackerPath, 'utf8'));
    const index = data.percCodeIndex ?? 0;

    // Parallel workers can read the same index at once; the worker ID keeps names unique.
    const workerId = process.env.CUCUMBER_WORKER_ID;
    const workerSuffix = workerId !==undefined? `_w${workerId}` : '';
    return {
      name: `Plan_Auto_${index}${workerSuffix}`,
      description: `Automation Plan Description ${index}`,
      index
    };
  }
}