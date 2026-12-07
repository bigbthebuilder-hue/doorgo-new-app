import type { NextConfig } from 'next';
import { connections } from './lib/environment/contract.mjs';
// Gate before compilation or prerendering: Preview must never inherit Live connections.
const mode = connections(process.env);
const nextConfig: NextConfig = { env: { NEXT_PUBLIC_DOORGO_ENVIRONMENT: mode } };
export default nextConfig;
