import 'server-only';

import { getCurrentDoorGoAccess } from '@/lib/auth/current-access';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import {
  createProductionBookingCompletionExecutors,
  getProductionCompletionAuthorizationError,
  productionBookingCompletionFailure,
  type CompleteProductionBookingRequest,
  type ProductionBookingCompletionResult,
  type ReopenProductionBookingRequest,
} from './production-booking-completion-contract';

const executors = createProductionBookingCompletionExecutors(async () => {
  const supabase = await createAuthenticatedSupabaseServerClient();
  return async (name, parameters) => {
    const { data, error } = await supabase.rpc(name, parameters);
    return { data, error };
  };
});

async function managedCompletion(request:CompleteProductionBookingRequest|ReopenProductionBookingRequest,operation:'complete'|'reopen'):Promise<ProductionBookingCompletionResult>{
 const version=request.allocation!;const client=await createAuthenticatedSupabaseServerClient();
 const {data,error}=await client.rpc('dg_change_production_allocation',{p_command_id:request.commandId,p_job_id:version.jobId,p_expected_revision:version.expectedRevision,p_operation:operation,p_input:{jobRevision:version.jobRevision,bookingId:request.bookingId,updatedAt:version.updatedAt,...('reason' in request?{reason:request.reason}:{})}});
 if(error)return{ok:false,code:error.message.includes('stale_')?'stale_booking':'unavailable',message:'Reload the current production allocation before retrying.'};
 const e=data?.completionEvent;
 if(!e||e.booking_id!==request.bookingId)return productionBookingCompletionFailure('malformed_response');
 return{ok:true,event:{eventId:e.event_id,bookingId:e.booking_id,productionDate:e.production_date,previousCompletedAt:e.previous_completed_at,resultingCompletedAt:e.resulting_completed_at,occurredAt:e.occurred_at,actionType:e.action_type,status:e.action_type}};
}

async function authorize(): Promise<ProductionBookingCompletionResult | null> {
  const access = await getCurrentDoorGoAccess();
  const error = getProductionCompletionAuthorizationError(access);
  return error ? productionBookingCompletionFailure(error) : null;
}

export async function completeProductionBookingWithAccess(
  request: CompleteProductionBookingRequest,
): Promise<ProductionBookingCompletionResult> {
  try {
    const authorizationFailure = await authorize();
    return authorizationFailure ?? await (request.allocation?managedCompletion(request,'complete'):executors.complete(request));
  } catch {
    return productionBookingCompletionFailure('unavailable');
  }
}

export async function reopenProductionBookingWithAccess(
  request: ReopenProductionBookingRequest,
): Promise<ProductionBookingCompletionResult> {
  try {
    const authorizationFailure = await authorize();
    return authorizationFailure ?? await (request.allocation?managedCompletion(request,'reopen'):executors.reopen(request));
  } catch {
    return productionBookingCompletionFailure('unavailable');
  }
}
