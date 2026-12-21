import fs from 'fs';
import path from 'path';

const RECORD_FILE = path.join('test-data', 'studentPaymentRecords.csv');
const HEADER = 'dateTime,studentId,term,bank,amount,result\n';

export interface PaymentRecord {
  studentId: string;
  term: string;
  bank: string;
  amount?: string;
  result: 'passed' | 'failed';
}

// Appends one line per attempted student payment - never overwrites earlier lines.
// An empty amount means the run stopped before the amount was entered.
export function recordPayment(record: PaymentRecord): void {
  fs.mkdirSync(path.dirname(RECORD_FILE), { recursive: true });
  if (!fs.existsSync(RECORD_FILE)) {
    fs.writeFileSync(RECORD_FILE, HEADER);
  }
  const cell = (value: string | undefined) => `"${(value ?? '').replace(/"/g, '""')}"`;
  const line = [new Date().toISOString(), record.studentId, record.term, record.bank, record.amount, record.result]
    .map(cell)
    .join(',');
  fs.appendFileSync(RECORD_FILE, `${line}\n`);
}
