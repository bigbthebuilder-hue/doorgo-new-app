-- Synthetic local fixtures only. Executed by the disposable PGlite runner.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
CREATE FUNCTION pg_temp.price_save(lines jsonb, changes jsonb DEFAULT '[]', expected bigint DEFAULT NULL) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r bigint;
BEGIN
 r:=(public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false)->'job'->>'revision')::bigint;
 RETURN public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',COALESCE(expected,r),
 '{"customer":"TEST Stock Doors","lifecycle_stage":"Draft","shop_hours":4,"shop_hours_source":"Manual"}',lines,changes);
END;$$;
SET ROLE authenticated;
DO $test$
DECLARE a jsonb:='{"line_id":"d0620000-0000-4000-8000-000000000001","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":2}';
 b jsonb; c jsonb; result jsonb; snap jsonb; rev bigint; err text; prices text;
BEGIN
 IF public.dg_selling_price_contract()<>1 THEN RAISE EXCEPTION 'capability'; END IF;
 -- Old unpriced payload remains unpriced, unchanged qty and barcode metadata.
 result:=pg_temp.price_save(jsonb_build_array(a));
 IF result->'lines'->0->'glass_calc'->>'sellingPrice' IS NOT NULL OR result->'lines'->0->'qty'<>'2' THEN RAISE EXCEPTION 'unpriced regression'; END IF;
 -- Explicit aware first price; null baseline is distinct from omission.
 a:=jsonb_set(a,'{glass_calc}','{"sellingPriceChange":{"expected":null,"value":"125.50"}}');
 result:=pg_temp.price_save(jsonb_build_array(a));
 IF result->'lines'->0->'glass_calc'->>'sellingPrice'<>'125.50' THEN RAISE EXCEPTION 'set price'; END IF;
 IF result->'lines'->0->'glass_calc' ? 'sellingPriceChange' THEN RAISE EXCEPTION 'protocol persisted'; END IF;
 -- Rollback/legacy app edits ordinary notes, omitting all geometry metadata.
 a:=a-'glass_calc'; a:=a||'{"notes":"TEST old client notes"}';
 result:=pg_temp.price_save(jsonb_build_array(a));
 IF result->'lines'->0->'glass_calc'->>'sellingPrice'<>'125.50' THEN RAISE EXCEPTION 'legacy loss'; END IF;
 -- Legacy structural edits and missing lines fail with no partial header/row changes.
 snap:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);
 BEGIN PERFORM pg_temp.price_save(jsonb_build_array(a||'{"qty":1}')); RAISE EXCEPTION 'accepted legacy quantity';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'selling_price.price_aware_edit_required' THEN RAISE; END IF; END;
 BEGIN PERFORM pg_temp.price_save(jsonb_build_array(a||'{"line_id":"d0620000-0000-4000-8000-000000000099"}')); RAISE EXCEPTION 'accepted omitted line';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'selling_price.price_aware_edit_required' THEN RAISE; END IF; END;
 IF public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false) IS DISTINCT FROM snap THEN RAISE EXCEPTION 'failed save changed aggregate'; END IF;
 -- A stale price expectation and stale revision fail independently.
 a:=jsonb_set(a,'{glass_calc}','{"sellingPriceChange":{"expected":"1.00","value":"100.00"}}');
 BEGIN PERFORM pg_temp.price_save(jsonb_build_array(a)); RAISE EXCEPTION 'accepted stale price';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'selling_price.stale_price' THEN RAISE; END IF; END;
 BEGIN PERFORM pg_temp.price_save(jsonb_build_array(a),'[]',0); RAISE EXCEPTION 'accepted stale revision';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.stale_revision' THEN RAISE; END IF; END;
 -- Aware increase, then separation preserves price on both lines.
 a:=jsonb_set(a,'{glass_calc}','{"sellingPriceChange":{"expected":"125.50","value":"125.50"}}');
 result:=pg_temp.price_save(jsonb_build_array(a||'{"qty":3}'));
 a:=a||'{"qty":2}';
 b:=(a||'{"line_id":"d0620000-0000-4000-8000-000000000002","line_index":2,"qty":1}')||'{"glass_calc":{"sellingPriceChange":{"expected":null,"value":"125.50"}}}';
 result:=pg_temp.price_save(jsonb_build_array(a,b));
 IF (SELECT count(*) FROM jsonb_array_elements(result->'lines') x WHERE x->>'line_status'='Active' AND x->'glass_calc'->>'sellingPrice'='125.50')<>2 THEN RAISE EXCEPTION 'split price'; END IF;
 -- Consolidate the same price; quantity preserved and identifiers CAS remains atomic.
 b:=b||'{"line_status":"Merged","glass_calc":{"sellingPriceChange":{"expected":"125.50","value":"125.50"}}}';
 result:=pg_temp.price_save(jsonb_build_array(a||'{"qty":3}',b));
 IF result->'lines'->0->'qty'<>'3' THEN RAISE EXCEPTION 'merge qty'; END IF;
 a:=a||'{"qty":3}';
 -- Add a distinct-price line then attempt to merge it into the 125.50 line.
 c:=(a||'{"line_id":"d0620000-0000-4000-8000-000000000003","line_index":3,"qty":1}')||'{"glass_calc":{"sellingPriceChange":{"expected":null,"value":"50.00"}}}';
 result:=pg_temp.price_save(jsonb_build_array(a,b,c));
 c:=c||'{"line_status":"Merged","glass_calc":{"sellingPriceChange":{"expected":"50.00","value":"50.00"}}}';
 snap:=result;
 BEGIN PERFORM pg_temp.price_save(jsonb_build_array(a||'{"qty":4}',b,c)); RAISE EXCEPTION 'accepted differing-price merge';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'selling_price.incompatible_merge' THEN RAISE; END IF; END;
 IF public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false) IS DISTINCT FROM snap THEN RAISE EXCEPTION 'merge failure partial'; END IF;
 c:=c||'{"line_status":"Active"}';
 -- Later label CAS failure rolls back earlier aggregate and price updates.
 a:=jsonb_set(a,'{glass_calc}','{"sellingPriceChange":{"expected":"125.50","value":"99.00"}}');
 BEGIN
  PERFORM pg_temp.price_save(jsonb_build_array(a,b,c),'[{"lineId":"d0620000-0000-4000-8000-000000000001","changes":{"productCode":{"expected":"WRONG","value":"NEW"}}}]');
  RAISE EXCEPTION 'accepted wrong barcode baseline';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.stale_labels' THEN RAISE; END IF; END;
 IF public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false) IS DISTINCT FROM snap THEN RAISE EXCEPTION 'late CAS partial'; END IF;
 -- Invalid amounts and malformed change objects fail atomically.
 FOR prices IN SELECT unnest(ARRAY['-1.00','1.001','NaN','99999999.00']) LOOP
  BEGIN
   PERFORM pg_temp.price_save(jsonb_build_array(jsonb_set(a,'{glass_calc}',jsonb_build_object('sellingPriceChange',jsonb_build_object('expected','125.50','value',prices))),b,c));
   RAISE EXCEPTION 'invalid amount accepted';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'selling_price.invalid_price' THEN RAISE; END IF; END;
 END LOOP;
 IF public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false) IS DISTINCT FROM snap THEN RAISE EXCEPTION 'invalid price partial'; END IF;
 -- Explicit removal succeeds; null is a real clear, omission never clears.
 a:=jsonb_set(a,'{glass_calc}','{"sellingPriceChange":{"expected":"125.50","value":null}}');
 c:=jsonb_set(c,'{glass_calc}','{"sellingPriceChange":{"expected":"50.00","value":null}}');
 b:=jsonb_set(b,'{glass_calc}','{"sellingPriceChange":{"expected":"125.50","value":null}}');
 result:=pg_temp.price_save(jsonb_build_array(a,b,c));
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(result->'lines') x WHERE x->'glass_calc'->>'sellingPrice' IS NOT NULL) THEN RAISE EXCEPTION 'clear failed'; END IF;
 IF result->'lines'->0->'glass_calc'->>'labelProductCode'<>'TEST-PRODUCT' OR result->'lines'->0->'glass_calc'->>'labelSlabSku'<>'TEST-SLAB' THEN RAISE EXCEPTION 'barcode changed'; END IF;
 -- Draft stock quote saves may estimate hours without any dated capacity booking.

 IF (result->'job'->>'shop_date') IS NOT NULL THEN RAISE EXCEPTION 'stock quote scheduled'; END IF;
END;$test$;
-- Actual quote creation with a price, followed by an explicit clear before SQL restoration.
DO $$ DECLARE j jsonb; lines jsonb; job_id uuid; BEGIN
 j:=public.dg_create_native_job('d0610000-0000-4000-8000-000000000088','native',NULL,NULL,
 '{"customer":"TEST Stock Doors Quote","biztrack_sales_order":"9999900","lifecycle_stage":"Draft","shop_hours":4}',
 '[{"line_id":"d0620000-0000-4000-8000-000000000088","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":1,"glass_calc":{"sellingPrice":"250.00"}}]');
 job_id:=(j->'job'->>'internal_job_id')::uuid;
 IF j->'lines'->0->'glass_calc'->>'sellingPrice'<>'250.00' OR j->'job'->>'shop_date' IS NOT NULL THEN RAISE EXCEPTION 'priced quote creation'; END IF;
 lines:=jsonb_build_array(jsonb_set(j->'lines'->0,'{glass_calc}','{"sellingPriceChange":{"expected":"250.00","value":null}}'));
 -- Submit only the allowlisted minimal line fields, not output audit columns.
 PERFORM public.dg_update_native_job(job_id,(j->'job'->>'revision')::bigint,
 '{"customer":"TEST Stock Doors Quote","biztrack_sales_order":"9999900","lifecycle_stage":"Draft"}',
 '[{"line_id":"d0620000-0000-4000-8000-000000000088","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":1,"glass_calc":{"sellingPriceChange":{"expected":"250.00","value":null}}}]');
END; $$;
-- Viewer denied; revoked auth cannot access the new capability or existing saves.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000004',false);
DO $$ BEGIN
 BEGIN PERFORM pg_temp.price_save('[{"line_id":"d0620000-0000-4000-8000-000000000001","line_index":1,"mode":"Interior","config":"D","width":"30","height":"80","qty":3}]'); RAISE EXCEPTION 'viewer save allowed';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.permission_required' THEN RAISE; END IF; END;
 BEGIN PERFORM public.dg_selling_price_contract(); RAISE EXCEPTION 'viewer allowed';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.permission_required' THEN RAISE; END IF; END;
END;$$;
RESET ROLE;

DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND production_date IS NOT NULL AND deleted_at IS NULL AND cancelled_at IS NULL) THEN RAISE EXCEPTION 'stock quote consumed capacity'; END IF;
END; $$;

DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM public.dg_native_job_lines WHERE glass_calc->>'sellingPrice' IS NOT NULL) THEN RAISE EXCEPTION 'SQL restoration requires no prices'; END IF;
 IF has_function_privilege('anon','public.dg_selling_price_contract()','EXECUTE') OR has_function_privilege('service_role','public.dg_selling_price_contract()','EXECUTE') THEN RAISE EXCEPTION 'capability ACL'; END IF;
END; $$;

-- An inactive account cannot use either price capability or the existing save.
UPDATE public.dg_user_profiles SET active=false WHERE user_id='d0600000-0000-4000-8000-000000000002';
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
SET ROLE authenticated;
DO $$ BEGIN
 BEGIN PERFORM public.dg_selling_price_contract(); RAISE EXCEPTION 'INACTIVE_ALLOWED';
 EXCEPTION WHEN OTHERS THEN IF SQLERRM='INACTIVE_ALLOWED' THEN RAISE; END IF; END;
 BEGIN PERFORM public.dg_update_native_job('d0610000-0000-4000-8000-000000000001',1,'{}','[]'); RAISE EXCEPTION 'INACTIVE_SAVE_ALLOWED';
 EXCEPTION WHEN OTHERS THEN IF SQLERRM='INACTIVE_SAVE_ALLOWED' THEN RAISE; END IF; END;
END; $$;
RESET ROLE;
