import 'server-only';
import { connections } from './contract.mjs';
export function serverEnvironment() {
  const built = process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT;
  if (built !== 'live' && built !== 'test') throw new Error('DoorGo build identity missing');
  return connections(process.env,built);
}
