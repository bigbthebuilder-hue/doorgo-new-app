// In-memory PostgreSQL rehearsal using the pinned schema-only inputs.
// The only accepted external input is a local PGlite module path.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { isAbsolute } from 'node:path';
import { pathToFileURL } from 'node:url';
import { buildBlankPilotSql } from './prepare-blank-schema.mjs';

export async function setupDisposablePilotDatabase(entryPath) {
  if (!entryPath || !isAbsolute(entryPath)) throw new Error('Supply an absolute scratch-installed PGlite entry point');
  const entry = pathToFileURL(entryPath);
  const { PGlite } = await import(entry.href);
  const { pgcrypto } = await import(new URL('contrib/pgcrypto.js', entry).href);
  const db = new PGlite({ extensions: { pgcrypto } });
  const sql = name => readFileSync(new URL('../../supabase/pilot/' + name, import.meta.url), 'utf8');
  try {
    await db.exec(`CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role BYPASSRLS;
      CREATE SCHEMA auth; CREATE SCHEMA extensions;
      CREATE EXTENSION pgcrypto WITH SCHEMA extensions;
      CREATE TABLE auth.users(id uuid PRIMARY KEY,email text,email_confirmed_at timestamptz);
      CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$SELECT nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
      GRANT USAGE ON SCHEMA auth TO authenticated;`);
    await db.exec(buildBlankPilotSql(ref=>execFileSync('git',['show',ref],{encoding:'utf8',maxBuffer:8e6}), 'SELECT 1;'));
    await db.exec(sql('001-dedicated-capabilities.sql'));
    await db.exec(sql('002-order-numbering.sql'));
    await db.exec('ALTER SEQUENCE dg_blank_pilot.dg_native_job_reference_seq START WITH 1 RESTART WITH 1');
    return db;
  } catch(error) {
    await db.close();
    throw error;
  }
}
