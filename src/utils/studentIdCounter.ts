import fs from 'fs';
import path from 'path';

const COUNTER_FILE = path.join('.state', 'pay-now-student-id.txt');

// Hands out the next student ID and saves the one after it, so every payment gets a fresh
// student (1000000001, 1000000002, ...). The first ID comes from the fixture; delete
// .state/pay-now-student-id.txt to start over. Not safe for parallel runs.
export function nextStudentId(firstId: string): string {
  const current = fs.existsSync(COUNTER_FILE) ? fs.readFileSync(COUNTER_FILE, 'utf-8').trim() : firstId;
  fs.mkdirSync(path.dirname(COUNTER_FILE), { recursive: true });
  fs.writeFileSync(COUNTER_FILE, String(BigInt(current) + 1n));
  return current;
}
