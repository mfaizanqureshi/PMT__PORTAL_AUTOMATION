import sql from 'mssql';
import dotenv from 'dotenv';

dotenv.config();

// One pool per Cucumber worker process, created lazily on first query and closed in
// the AfterAll hook. Mirrors ApiClient's role: steps pass only a query + params.
let pool: sql.ConnectionPool | undefined;

function buildConfig(): sql.config {
  const { DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME, DB_ENCRYPT, DB_TRUST_SERVER_CERTIFICATE } = process.env;

  if (!DB_HOST || !DB_USER || !DB_PASSWORD || !DB_NAME) {
    throw new Error('DB_HOST, DB_USER, DB_PASSWORD and DB_NAME must be set in .env before running DB-backed scenarios.');
  }

  return {
    server: DB_HOST,
    port: DB_PORT ? Number(DB_PORT) : 1433,
    user: DB_USER,
    password: DB_PASSWORD,
    database: DB_NAME,
    options: {
      encrypt: DB_ENCRYPT !== 'false',
      trustServerCertificate: DB_TRUST_SERVER_CERTIFICATE === 'true',
    },
    pool: { max: 5, min: 0, idleTimeoutMillis: 30000 },
  };
}

export async function getPool(): Promise<sql.ConnectionPool> {
  if (!pool) {
    pool = await new sql.ConnectionPool(buildConfig()).connect();
  }
  return pool;
}

// Runs a query with optional named parameters (@name in the SQL) and returns the rows.
export async function query<T = any>(text: string, params: Record<string, unknown> = {}): Promise<T[]> {
  const request = (await getPool()).request();
  for (const [name, value] of Object.entries(params)) {
    request.input(name, value);
  }
  const result = await request.query<T>(text);
  return result.recordset ?? [];
}

// Convenience for queries that must return exactly one row (throws otherwise).
export async function queryOne<T = any>(text: string, params: Record<string, unknown> = {}): Promise<T> {
  const rows = await query<T>(text, params);
  if (rows.length !== 1) {
    throw new Error(`Expected exactly 1 row but got ${rows.length} for query: ${text}`);
  }
  return rows[0];
}

export async function closePool(): Promise<void> {
  await pool?.close();
  pool = undefined;
}
