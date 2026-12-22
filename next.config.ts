import type { NextConfig } from "next";
import { assertPilotRouting } from "./lib/supabase/pilot-routing";

assertPilotRouting(process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT, process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.VERCEL_ENV);
assertPilotRouting(process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT, process.env.SUPABASE_URL, process.env.VERCEL_ENV);

const nextConfig: NextConfig = {};
export default nextConfig;
