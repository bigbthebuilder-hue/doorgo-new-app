-- READ-ONLY GUARD ONLY. This file does not roll anything back.
-- This standalone check is not a race-free restoration authorization. A later
-- approved restoration must recheck under a DoorGo-line-table lock and restore
-- routines/remove capability together in one reviewed transaction.
-- App rollback should KEEP the database extension. Do not run on a hosted target
-- without separately approved rollback scope and captured original definitions.
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM public.dg_native_job_lines WHERE glass_calc->>'sellingPrice' IS NOT NULL
   OR glass_calc ? 'sellingPriceChange') THEN
  RAISE EXCEPTION 'selling_price.do_not_remove_protection_while_prices_exist';
 END IF;
END; $$;
-- Restore the two captured original function definitions/owners/ACLs ONLY after
-- this gate and explicit approval. Then remove dg_selling_price_contract().
