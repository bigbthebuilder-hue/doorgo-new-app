-- GENERATED schema only; review manifest and select target independently. No historical migration replay.
BEGIN;
SET LOCAL search_path=pg_catalog, public, extensions;
SET LOCAL check_function_bodies=off;
DO $guard$ BEGIN IF current_user <> 'postgres' OR current_setting('doorgo.setup_target',true) IS DISTINCT FROM 'pxklvpkngpyglrgiwmwy' THEN RAISE EXCEPTION 'test_setup.target_required'; END IF; END $guard$;
DO $collision$ BEGIN IF EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND starts_with(c.relname,'dg_')) OR EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON n.oid=t.typnamespace WHERE n.nspname='public' AND starts_with(t.typname,'dg_')) OR EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.proname IN ('add_fulfillment_backorder','add_fulfillment_backorder_auto','apply_google_production_reconciliation_existing','apply_google_production_reconciliation_new','assign_current_fulfillment_portion','assign_native_production_job_link','assign_production_booking_day_order','calendar_complete_production_booking','calendar_item_edit_snapshot','calendar_linked_fulfillment_notes','calendar_place_production_booking','calendar_reopen_production_booking','calendar_reorder_production_day','calendar_reorder_production_needs_attention','calendar_reschedule_production_booking','calendar_staff_away_capacity_drag_max','complete_fulfillment_orders','complete_production_booking','convert_calendar_note','create_calendar_item','create_production_flow_checkpoint','delete_calendar_item','delete_calendar_production_booking','delete_capacity_closure','delete_fulfillment_backorder','delete_special_day','delete_staff_away_period','dg_admin_list_users','dg_admin_provision_user','dg_admin_require_password_change','dg_admin_set_user_active','dg_admin_update_permissions','dg_apply_staff_away_to_capacity_row','dg_archive_native_job','dg_business_eligible','dg_calendar_exception_scope','dg_calendar_require_use','dg_capacity_exception_is_closed','dg_capacity_override_value','dg_create_native_job','dg_create_transferred_native_job','dg_delete_native_job','dg_effective_module_grants','dg_enforce_native_job_identity_immutability','dg_fulfillment_day_order','dg_get_native_job','dg_gregorian_easter','dg_guard_administrator_profile','dg_guard_last_administrator','dg_job_production_is_complete','dg_list_native_jobs','dg_password_deactivate','dg_password_employee_snapshot','dg_password_finish','dg_password_lock_state','dg_password_reconcile','dg_password_request_reactivation','dg_password_request_reset','dg_password_require_change','dg_password_reserve','dg_password_settle','dg_recalculate_capacity_exception_date','dg_recalculate_capacity_exception_range','dg_recalculate_staff_away_capacity','dg_refresh_effective_module_grants','dg_regional_holiday_candidates','dg_require_business_access','dg_sales_order_family','dg_settings_scope','dg_special_day_capacity','dg_staff_away_deduction','dg_staff_away_full_day_impact','dg_staff_away_is_working_day','dg_staff_away_legacy_roster_key','dg_staff_away_scope','dg_staff_away_write_location','dg_update_native_door_labels','dg_update_native_job','dg_users_record','dg_users_require_access','dg_users_validate_permissions','dg_validate_direct_dimension_glass_source','enforce_active_fulfillment_order_ownership','enforce_current_fulfillment_portion','ensure_primary_fulfillment_order_membership','load_calendar_staff_away_range','load_capacity_exceptions_calendar_range','load_effective_daily_capacity','load_manager_capacity_configuration','load_manager_capacity_exceptions','load_staff_away_calendar_range','move_calendar_item','move_fulfillment_order','move_production_booking_to_today','parse_production_booking_date','place_production_booking','prevent_duplicate_linked_fulfillment_item','preview_google_production_reconciliation','preview_missing_google_production_bookings','preview_new_google_production_events','read_production_flow_checkpoint_day','read_recent_production_flow_checkpoint_history','read_recent_production_recovery_bookings','record_production_reconciliation_run','reject_production_booking_completion_event_mutation','reject_production_booking_delete_event_mutation','reject_production_booking_move_mutation','reject_production_reconciliation_run_mutation','reject_production_status_event_mutation','reopen_production_booking','reorder_calendar_items','reorder_production_day','reorder_production_needs_attention','reschedule_production_booking','resolve_manager_capacity_configuration','retire_deleted_fulfillment_portion_item','revise_production_flow_checkpoint','save_calendar_item_edit','save_capacity_closure','save_capacity_override','save_capacity_staff_configuration','save_company_workweek','save_special_day','save_staff_away_period','schedule_linked_fulfillment','search_calendar_linkable_jobs','set_calendar_item_completion','set_fulfillment_included_orders','set_fulfillment_item_type','set_fulfillment_order_dispositions','set_regional_holiday_enabled','sync_calendar_fulfillment_to_native_job','sync_native_job_calendar_obligations','sync_native_job_fulfillment_obligation','sync_native_job_shop_date_to_production','update_calendar_note','validate_production_flow_checkpoint_links','validate_production_status_event_supersession','void_production_flow_checkpoint')) THEN RAISE EXCEPTION 'test_setup.object_collision'; END IF; END $collision$;
CREATE SEQUENCE public."dg_native_job_reference_seq" AS bigint INCREMENT 1 MINVALUE 1 MAXVALUE 9223372036854775807 START 7 CACHE 1 NO CYCLE;
CREATE TABLE public."dg_administration_guard" ("singleton" boolean DEFAULT true NOT NULL,
"revision" bigint DEFAULT 0 NOT NULL);
ALTER TABLE public."dg_administration_guard" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_backend_locations" ("job_id" text NOT NULL,
"backend" text NOT NULL,
"source_table" text,
"created_at" timestamp with time zone DEFAULT now() NOT NULL,
"updated_at" timestamp with time zone DEFAULT now() NOT NULL);
ALTER TABLE public."dg_backend_locations" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_calendar_edit_events" ("command_id" uuid NOT NULL,
"item_key" text NOT NULL,
"actor_user_id" uuid NOT NULL,
"before_values" jsonb NOT NULL,
"after_values" jsonb NOT NULL,
"occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL);
ALTER TABLE public."dg_calendar_edit_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_calendar_item_events" ("event_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"command_id" uuid NOT NULL,
"item_id" uuid NOT NULL,
"action_type" text NOT NULL,
"from_scheduled_date" date,
"to_scheduled_date" date,
"from_day_order" bigint,
"to_day_order" bigint,
"actor_user_id" uuid NOT NULL,
"occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"destination_was_closed" boolean DEFAULT false NOT NULL,
"detail" jsonb DEFAULT '{}'::jsonb NOT NULL);
ALTER TABLE public."dg_calendar_item_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_calendar_item_orders" ("item_id" uuid NOT NULL,
"portion_id" uuid NOT NULL,
"attached_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"attached_by_user_id" uuid NOT NULL,
"send_on_completion" boolean DEFAULT true NOT NULL);
ALTER TABLE public."dg_calendar_item_orders" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_calendar_items" ("item_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"item_type" text NOT NULL,
"scheduled_date" date,
"linked_internal_job_id" uuid,
"order_family_key" text,
"customer_name" text NOT NULL,
"sales_order" text,
"salesperson" text,
"timing" text,
"fulfillment_note" text,
"title" text,
"details" text,
"day_order" bigint NOT NULL,
"completed_at" timestamp with time zone,
"completed_by_user_id" uuid,
"revision" bigint DEFAULT 1 NOT NULL,
"deleted_at" timestamp with time zone,
"deleted_by_user_id" uuid,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL,
"current_portion_id" uuid);
ALTER TABLE public."dg_calendar_items" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_calendar_links" ("link_id" text NOT NULL,
"job_id" text,
"calendar_id" text,
"calendar_event_id" text,
"calendar_type" text,
"source" text,
"salesperson" text,
"production_date" text,
"created_at" timestamp with time zone,
"updated_at" timestamp with time zone,
"mirrored_at" timestamp with time zone DEFAULT now() NOT NULL,
"raw_link" jsonb DEFAULT '{}'::jsonb NOT NULL);
ALTER TABLE public."dg_calendar_links" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_capacity_closures" ("closure_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"company_location" text NOT NULL,
"start_date" date NOT NULL,
"end_date" date NOT NULL,
"title" text NOT NULL,
"details" text,
"revision" bigint DEFAULT 1 NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL,
"deleted_at" timestamp with time zone,
"deleted_by_user_id" uuid);
ALTER TABLE public."dg_capacity_closures" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_capacity_exception_events" ("event_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"command_id" uuid NOT NULL,
"company_location" text NOT NULL,
"entity_type" text NOT NULL,
"entity_key" text NOT NULL,
"action_type" text NOT NULL,
"previous_values" jsonb,
"new_values" jsonb,
"actor_user_id" uuid NOT NULL,
"occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL);
ALTER TABLE public."dg_capacity_exception_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_capacity_overrides" ("company_location" text NOT NULL,
"override_date" date NOT NULL,
"override_capacity" numeric(8,2) NOT NULL,
"reason" text,
"revision" bigint DEFAULT 1 NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL);
ALTER TABLE public."dg_capacity_overrides" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_capacity_staff" ("staff_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"company_location" text NOT NULL,
"display_name" text NOT NULL,
"active" boolean DEFAULT true NOT NULL,
"linked_user_id" uuid,
"revision" bigint DEFAULT 1 NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL);
ALTER TABLE public."dg_capacity_staff" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_company_calendar_settings" ("company_location" text NOT NULL,
"region_code" text DEFAULT 'CA-BC'::text NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_by_user_id" uuid);
ALTER TABLE public."dg_company_calendar_settings" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_company_workweek_versions" ("workweek_version_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"company_location" text NOT NULL,
"effective_from" date NOT NULL,
"revision" bigint DEFAULT 1 NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL);
ALTER TABLE public."dg_company_workweek_versions" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_company_workweek_weekdays" ("workweek_version_id" uuid NOT NULL,
"weekday" smallint NOT NULL);
ALTER TABLE public."dg_company_workweek_weekdays" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_daily_capacity" ("production_date" date NOT NULL,
"available_hours" numeric(8,2),
"staff_capacity_hours" numeric(8,2),
"deduction_hours" numeric(8,2),
"capacity_source" text NOT NULL,
"is_closed" boolean DEFAULT false NOT NULL,
"notes" text,
"details" jsonb DEFAULT '{}'::jsonb NOT NULL,
"source_system" text DEFAULT 'apps-script-bridge'::text NOT NULL,
"calculated_at" timestamp with time zone,
"mirrored_at" timestamp with time zone,
"created_at" timestamp with time zone DEFAULT now() NOT NULL,
"updated_at" timestamp with time zone DEFAULT now() NOT NULL);
ALTER TABLE public."dg_daily_capacity" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_fulfillment_order_portions" ("portion_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"linked_internal_job_id" uuid NOT NULL,
"family_key" text NOT NULL,
"sales_order" text NOT NULL,
"customer_name" text NOT NULL,
"salesperson" text,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"deleted_at" timestamp with time zone,
"deleted_by_user_id" uuid);
ALTER TABLE public."dg_fulfillment_order_portions" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_job_lines" ("line_id" text NOT NULL,
"job_id" text NOT NULL,
"line_index" integer NOT NULL,
"mode" text,
"customer" text,
"site_address" text,
"timestamp" timestamp with time zone,
"door_type" text,
"config" text,
"width" text,
"height" text,
"custom_slab" text,
"custom_slab_width" text,
"custom_slab_height" text,
"hand" text,
"prep" text,
"glass" text,
"jamb_width" text,
"jamb_type" text,
"sill" text,
"weatherstrip" text,
"hinge_type" text,
"notes" text,
"qty" numeric DEFAULT 1 NOT NULL,
"line_status" text,
"last_saved_at" timestamp with time zone,
"ro_width" text,
"ro_height" text,
"material" text,
"door_thickness" text,
"glass_calc_status" text,
"glass_workorder_detail" text,
"glass_warnings" text,
"glass_blockers" text,
"glass_override" text,
"glass_units" jsonb DEFAULT '[]'::jsonb NOT NULL,
"glass_calc" jsonb,
"vendor_copy_text" text,
"rip_jamb" text,
"mirrored_at" timestamp with time zone DEFAULT now() NOT NULL,
"raw_line" jsonb DEFAULT '{}'::jsonb NOT NULL,
"updated_at" timestamp with time zone);
ALTER TABLE public."dg_job_lines" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_jobs" ("job_id" text NOT NULL,
"customer" text,
"site_address" text,
"status" text,
"active" text,
"created_at" timestamp with time zone,
"updated_at" timestamp with time zone,
"door_type" text,
"notes" text,
"hinge_color" text,
"shop_hours" numeric,
"delivery_date" text,
"customer_pickup_date" text,
"fulfillment_plan" text,
"scheduling_status" text,
"salesperson" text,
"shop_hours_source" text,
"po_numbers" jsonb DEFAULT '[]'::jsonb NOT NULL,
"shop_date" text,
"shop_date_source" text,
"job_stage" text,
"mirrored_at" timestamp with time zone DEFAULT now() NOT NULL,
"raw_job" jsonb DEFAULT '{}'::jsonb NOT NULL);
ALTER TABLE public."dg_jobs" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_native_job_create_commands" ("command_id" uuid NOT NULL,
"actor_user_id" uuid NOT NULL,
"request_fingerprint" text NOT NULL,
"internal_job_id" uuid NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL);
ALTER TABLE public."dg_native_job_create_commands" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_native_job_lines" ("line_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"internal_job_id" uuid NOT NULL,
"line_index" integer NOT NULL,
"line_status" text DEFAULT 'Active'::text NOT NULL,
"mode" text NOT NULL,
"door_type" text,
"config" text NOT NULL,
"width" text NOT NULL,
"height" text NOT NULL,
"custom_slab" text,
"custom_slab_width" text,
"custom_slab_height" text,
"hand" text,
"prep" text,
"glass" text,
"jamb_width" text,
"jamb_type" text,
"sill" text,
"weatherstrip" text,
"hinge_type" text,
"notes" text,
"qty" integer DEFAULT 1 NOT NULL,
"ro_width" text,
"ro_height" text,
"material" text,
"door_thickness" text,
"rip_jamb" text,
"glass_calc_status" text,
"glass_workorder_detail" text,
"vendor_copy_text" text,
"glass_warnings" jsonb DEFAULT '[]'::jsonb NOT NULL,
"glass_blockers" jsonb DEFAULT '[]'::jsonb NOT NULL,
"glass_override" jsonb,
"glass_units" jsonb DEFAULT '[]'::jsonb NOT NULL,
"glass_calc" jsonb,
"sidelight_type" text,
"sidelight_glass" text,
"transom_glass" text,
"sidelight_measurement_left" text,
"sidelight_measurement_right" text,
"panel_sidelight_width" text,
"panel_sidelights" jsonb DEFAULT '[]'::jsonb NOT NULL,
"include_diagram_on_work_order" boolean DEFAULT true NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL,
"sidelight_specifications" jsonb DEFAULT '[]'::jsonb NOT NULL,
"transom_t_bar_size" text,
"transom_glass_type_code" text,
"transom_custom_glass_description" text);
ALTER TABLE public."dg_native_job_lines" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_native_jobs" ("internal_job_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"biztrack_sales_order" text,
"door_go_reference" text,
"visible_identifier" text NOT NULL,
"visible_identifier_kind" text NOT NULL,
"origin" text NOT NULL,
"legacy_job_id" text,
"legacy_identifier_kind" text,
"revision" bigint DEFAULT 1 NOT NULL,
"lifecycle_stage" text DEFAULT 'Draft'::text NOT NULL,
"customer" text,
"site_address" text,
"phone" text,
"email" text,
"salesperson" text,
"notes" text,
"hinge_color" text,
"shop_hours" numeric(10,2),
"shop_hours_source" text,
"po_numbers" jsonb DEFAULT '[]'::jsonb NOT NULL,
"fulfillment_plan" text,
"delivery_date" date,
"customer_pickup_date" date,
"shop_date" date,
"shop_date_source" text,
"archived_at" timestamp with time zone,
"archived_by_user_id" uuid,
"archive_reason" text,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL,
"transfer_source_system" text,
"transfer_schema" text,
"transfer_version" integer,
"transfer_source_identifier_kind" text,
"transfer_source_identifier_value" text,
"transfer_source_saved_at" timestamp with time zone,
"transfer_exported_at" timestamp with time zone,
"transfer_source_fingerprint" text);
ALTER TABLE public."dg_native_jobs" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_password_operations" ("operation_id" uuid NOT NULL,
"user_id" uuid NOT NULL,
"generation" bigint NOT NULL,
"kind" text NOT NULL,
"state" text NOT NULL,
"outcome" text,
"reconciliation_reference" text,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"settled_at" timestamp with time zone);
ALTER TABLE public."dg_password_operations" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_password_setup_state" ("user_id" uuid NOT NULL,
"generation" bigint DEFAULT 1 NOT NULL,
"setup_required" boolean NOT NULL,
"reset_pending" boolean DEFAULT false NOT NULL);
ALTER TABLE public."dg_password_setup_state" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_permission_assignments" ("user_id" uuid NOT NULL,
"grants" jsonb NOT NULL);
ALTER TABLE public."dg_permission_assignments" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_booking_completion_events" ("event_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"command_id" uuid NOT NULL,
"booking_id" text NOT NULL,
"production_date" date NOT NULL,
"action_type" text NOT NULL,
"actor_user_id" uuid,
"actor_display_name_snapshot" text NOT NULL,
"occurred_at" timestamp with time zone NOT NULL,
"previous_completed_at" timestamp with time zone,
"resulting_completed_at" timestamp with time zone,
"reopen_reason" text,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL);
ALTER TABLE public."dg_production_booking_completion_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_booking_delete_events" ("event_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"command_id" uuid NOT NULL,
"booking_id" text NOT NULL,
"actor_user_id" uuid,
"actor_display_name_snapshot" text NOT NULL,
"occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"production_date" date,
"shop_hours_snapshot" numeric(10,2),
"original_updated_at_snapshot" timestamp with time zone NOT NULL,
"linked_internal_job_id" uuid,
"detail" jsonb DEFAULT '{}'::jsonb NOT NULL);
ALTER TABLE public."dg_production_booking_delete_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_booking_moves" ("move_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"command_id" uuid NOT NULL,
"booking_id" text NOT NULL,
"from_production_date" date,
"to_production_date" date,
"shop_hours_snapshot" numeric(10,2),
"actor_user_id" uuid,
"actor_display_name_snapshot" text NOT NULL,
"moved_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"original_updated_at_snapshot" timestamp with time zone,
"wholly_unstarted_acknowledged" boolean NOT NULL,
"source_system" text DEFAULT 'doorgo_native'::text NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"action_type" text NOT NULL,
"reason" text,
"destination_was_closed" boolean NOT NULL,
"closed_date_override_acknowledged" boolean NOT NULL);
ALTER TABLE public."dg_production_booking_moves" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_bookings" ("booking_id" text NOT NULL,
"job_id" text,
"calendar_id" text,
"calendar_event_id" text,
"title" text,
"production_date" text,
"start_time" timestamp with time zone,
"end_time" timestamp with time zone,
"shop_hours" numeric,
"salesperson" text,
"status" text,
"source" text,
"created_at" timestamp with time zone,
"updated_at" timestamp with time zone,
"mirrored_at" timestamp with time zone DEFAULT now() NOT NULL,
"raw_booking" jsonb DEFAULT '{}'::jsonb NOT NULL,
"schedule_status" text,
"booking_kind" text NOT NULL,
"board_visible" boolean,
"all_day" boolean,
"calendar_sync_state" text,
"last_calendar_sync_at" timestamp with time zone,
"locked" boolean,
"lock_reason" text,
"completed_at" timestamp with time zone,
"cancelled_at" timestamp with time zone,
"deleted_at" timestamp with time zone,
"created_by" text,
"updated_by" text,
"source_system" text,
"day_order" bigint NOT NULL,
"linked_internal_job_id" uuid);
ALTER TABLE public."dg_production_bookings" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_flow_checkpoints" ("checkpoint_id" uuid DEFAULT gen_random_uuid() NOT NULL,
"checkpoint_series_id" uuid DEFAULT gen_random_uuid() NOT NULL,
"production_date" date NOT NULL,
"opening_carry_hours" numeric(10,2) NOT NULL,
"checkpoint_status" text NOT NULL,
"revision_number" integer NOT NULL,
"supersedes_checkpoint_id" uuid,
"superseded_by_checkpoint_id" uuid,
"calculated_opening_carry_snapshot" numeric(10,2),
"adjustment_hours_snapshot" numeric(10,2),
"calculation_version" text,
"note" text,
"recorded_at" timestamp with time zone DEFAULT now() NOT NULL,
"recorded_by_user_id" uuid,
"actor_type" text NOT NULL,
"confirmed_at" timestamp with time zone,
"confirmed_by_user_id" uuid,
"source_system" text NOT NULL,
"created_at" timestamp with time zone DEFAULT now() NOT NULL);
ALTER TABLE public."dg_production_flow_checkpoints" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_reconciliation_runs" ("run_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"run_type" text NOT NULL,
"authority" text NOT NULL,
"window_start" date NOT NULL,
"window_end" date NOT NULL,
"actor_user_id" uuid NOT NULL,
"actor_display_name_snapshot" text NOT NULL,
"source_system" text DEFAULT 'google_calendar'::text NOT NULL,
"idempotency_key" text,
"summary" jsonb DEFAULT '{}'::jsonb NOT NULL,
"metadata" jsonb DEFAULT '{}'::jsonb NOT NULL,
"occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL);
ALTER TABLE public."dg_production_reconciliation_runs" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_production_status_events" ("event_id" uuid DEFAULT gen_random_uuid() NOT NULL,
"booking_id" text NOT NULL,
"event_type" text NOT NULL,
"effective_at" timestamp with time zone NOT NULL,
"recorded_at" timestamp with time zone DEFAULT now() NOT NULL,
"recorded_by_user_id" uuid,
"actor_type" text NOT NULL,
"source_system" text NOT NULL,
"note" text,
"supersedes_event_id" uuid,
"metadata" jsonb DEFAULT '{}'::jsonb NOT NULL,
"idempotency_key" text,
"created_at" timestamp with time zone DEFAULT now() NOT NULL);
ALTER TABLE public."dg_production_status_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_regional_holiday_settings" ("company_location" text NOT NULL,
"holiday_year" integer NOT NULL,
"holiday_key" text NOT NULL,
"enabled" boolean NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_by_user_id" uuid NOT NULL);
ALTER TABLE public."dg_regional_holiday_settings" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_settings" ("key" text NOT NULL,
"value" text,
"value_json" jsonb,
"updated_at" timestamp with time zone DEFAULT now() NOT NULL);
ALTER TABLE public."dg_settings" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_special_day_staff" ("special_day_id" uuid NOT NULL,
"staff_id" uuid NOT NULL,
"scheduled_hours" numeric(6,2) NOT NULL,
"productive_hours" numeric(6,2) NOT NULL);
ALTER TABLE public."dg_special_day_staff" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_special_days" ("special_day_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"company_location" text NOT NULL,
"special_date" date NOT NULL,
"title" text NOT NULL,
"details" text,
"revision" bigint DEFAULT 1 NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL,
"deleted_at" timestamp with time zone,
"deleted_by_user_id" uuid);
ALTER TABLE public."dg_special_days" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_staff_away_events" ("event_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"command_id" uuid NOT NULL,
"period_id" uuid NOT NULL,
"action_type" text NOT NULL,
"previous_values" jsonb,
"new_values" jsonb,
"actor_user_id" uuid NOT NULL,
"occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL);
ALTER TABLE public."dg_staff_away_events" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_staff_away_periods" ("period_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"company_location" text NOT NULL,
"staff_id" uuid NOT NULL,
"start_date" date NOT NULL,
"end_date" date NOT NULL,
"away_mode" text NOT NULL,
"partial_drag_hours" numeric(6,2),
"reason" text,
"revision" bigint DEFAULT 1 NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"updated_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL,
"updated_by_user_id" uuid NOT NULL,
"deleted_at" timestamp with time zone,
"deleted_by_user_id" uuid);
ALTER TABLE public."dg_staff_away_periods" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_staff_capacity_versions" ("capacity_version_id" uuid DEFAULT extensions.gen_random_uuid() NOT NULL,
"staff_id" uuid NOT NULL,
"effective_from" date NOT NULL,
"capacity_role" text NOT NULL,
"created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
"created_by_user_id" uuid NOT NULL);
ALTER TABLE public."dg_staff_capacity_versions" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_staff_capacity_weekdays" ("capacity_version_id" uuid NOT NULL,
"capacity_role" text NOT NULL,
"weekday" smallint NOT NULL,
"scheduled_hours" numeric(6,2) NOT NULL,
"productive_hours" numeric(6,2),
"away_impact_hours" numeric(6,2));
ALTER TABLE public."dg_staff_capacity_weekdays" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_user_permissions" ("user_id" uuid NOT NULL,
"permission_key" text NOT NULL,
"access_level" text NOT NULL,
"created_at" timestamp with time zone DEFAULT now() NOT NULL,
"updated_at" timestamp with time zone DEFAULT now() NOT NULL);
ALTER TABLE public."dg_user_permissions" ENABLE ROW LEVEL SECURITY;
CREATE TABLE public."dg_user_profiles" ("user_id" uuid NOT NULL,
"display_name" text NOT NULL,
"active" boolean DEFAULT true NOT NULL,
"is_manager" boolean DEFAULT false NOT NULL,
"company_location" text,
"created_at" timestamp with time zone DEFAULT now() NOT NULL,
"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
"must_change_password" boolean DEFAULT true NOT NULL,
"password_changed_at" timestamp with time zone);
ALTER TABLE public."dg_user_profiles" ENABLE ROW LEVEL SECURITY;
CREATE FUNCTION public.add_fulfillment_backorder(p_command_id uuid, p_linked_internal_job_id uuid, p_sales_order text, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_job public.dg_native_jobs%ROWTYPE;v_family text;v_sales_order text:=pg_catalog.btrim(p_sales_order);v_portion uuid;v_item uuid:=extensions.gen_random_uuid();v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_linked_internal_job_id IS NULL OR p_item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION USING MESSAGE='fulfillment.invalid_request';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='jobs' AND p.access_level='use') THEN RAISE EXCEPTION USING MESSAGE='fulfillment.jobs_permission_required';END IF;
  SELECT * INTO v_job FROM public.dg_native_jobs j WHERE j.internal_job_id=p_linked_internal_job_id AND j.archived_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.job_not_found';END IF;
  v_family:=public.dg_sales_order_family(v_job.biztrack_sales_order);
  IF v_family IS NULL OR public.dg_sales_order_family(v_sales_order) IS DISTINCT FROM v_family OR v_sales_order=v_family THEN RAISE EXCEPTION USING MESSAGE='fulfillment.wrong_order_family';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_fulfillment_family:'||p_linked_internal_job_id::text||':'||v_family,0));
  INSERT INTO public.dg_fulfillment_order_portions(linked_internal_job_id,family_key,sales_order,customer_name,salesperson,created_at,created_by_user_id)
  VALUES(p_linked_internal_job_id,v_family,v_sales_order,COALESCE(NULLIF(pg_catalog.btrim(v_job.customer),''),v_sales_order),v_job.salesperson,v_now,v_actor)
  RETURNING portion_id INTO v_portion;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));
  v_order:=public.dg_fulfillment_day_order(p_scheduled_date,NULL);
  INSERT INTO public.dg_calendar_items(item_id,item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,timing,fulfillment_note,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
  VALUES(v_item,p_item_type,p_scheduled_date,NULL,v_family,COALESCE(NULLIF(pg_catalog.btrim(v_job.customer),''),v_sales_order),v_sales_order,v_job.salesperson,NULLIF(pg_catalog.btrim(p_timing),''),COALESCE(NULLIF(pg_catalog.btrim(p_fulfillment_note),''),NULLIF(pg_catalog.btrim(v_job.notes),'')),v_order,v_now,v_now,v_actor,v_actor);
  INSERT INTO public.dg_calendar_item_orders(item_id,portion_id,attached_at,attached_by_user_id)VALUES(v_item,v_portion,v_now,v_actor);
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at,detail)
  VALUES(p_command_id,v_item,'create',p_scheduled_date,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('source','add_backorder','sales_order',v_sales_order));
  RETURN pg_catalog.jsonb_build_object('item_id',v_item,'portion_id',v_portion,'family_key',v_family,'sales_order',v_sales_order,'scheduled_date',p_scheduled_date);
EXCEPTION WHEN unique_violation THEN RAISE EXCEPTION USING MESSAGE='fulfillment.sales_order_exists';
END;$function$
;
CREATE FUNCTION public.add_fulfillment_backorder_auto(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_job public.dg_native_jobs%ROWTYPE;v_family text;v_sales_order text;v_portion uuid;v_item uuid:=extensions.gen_random_uuid();v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_linked_internal_job_id IS NULL OR p_item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION USING MESSAGE='fulfillment.invalid_request';END IF;
  SELECT * INTO v_job FROM public.dg_native_jobs j WHERE j.internal_job_id=p_linked_internal_job_id AND j.archived_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.job_not_found';END IF;
  v_family:=public.dg_sales_order_family(v_job.biztrack_sales_order);IF v_family IS NULL THEN RAISE EXCEPTION USING MESSAGE='fulfillment.wrong_order_family';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_fulfillment_family:'||p_linked_internal_job_id::text||':'||v_family,0));
  SELECT candidate::text INTO v_sales_order FROM pg_catalog.generate_series(v_job.biztrack_sales_order::bigint+1,v_job.biztrack_sales_order::bigint+4) candidate
    WHERE public.dg_sales_order_family(candidate::text)=v_family AND NOT EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions p WHERE p.linked_internal_job_id=p_linked_internal_job_id AND p.sales_order=candidate::text AND p.deleted_at IS NULL) ORDER BY candidate LIMIT 1;
  IF v_sales_order IS NULL THEN RAISE EXCEPTION USING MESSAGE='fulfillment.no_available_backorder';END IF;
  INSERT INTO public.dg_fulfillment_order_portions(linked_internal_job_id,family_key,sales_order,customer_name,salesperson,created_at,created_by_user_id)VALUES(p_linked_internal_job_id,v_family,v_sales_order,COALESCE(NULLIF(pg_catalog.btrim(v_job.customer),''),v_sales_order),v_job.salesperson,v_now,v_actor)RETURNING portion_id INTO v_portion;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));v_order:=public.dg_fulfillment_day_order(p_scheduled_date,NULL);
  INSERT INTO public.dg_calendar_items(item_id,item_type,scheduled_date,linked_internal_job_id,current_portion_id,order_family_key,customer_name,sales_order,salesperson,timing,fulfillment_note,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
  VALUES(v_item,p_item_type,p_scheduled_date,NULL,v_portion,v_family,COALESCE(NULLIF(pg_catalog.btrim(v_job.customer),''),v_sales_order),v_sales_order,v_job.salesperson,NULLIF(pg_catalog.btrim(p_timing),''),COALESCE(NULLIF(pg_catalog.btrim(p_fulfillment_note),''),NULLIF(pg_catalog.btrim(v_job.notes),'')),v_order,v_now,v_now,v_actor,v_actor);
  INSERT INTO public.dg_calendar_item_orders(item_id,portion_id,attached_at,attached_by_user_id)VALUES(v_item,v_portion,v_now,v_actor);
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at,detail)VALUES(p_command_id,v_item,'create',p_scheduled_date,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('source','calendar_add_backorder','sales_order',v_sales_order));
  RETURN pg_catalog.jsonb_build_object('item_id',v_item,'portion_id',v_portion,'family_key',v_family,'sales_order',v_sales_order,'scheduled_date',p_scheduled_date);
END;$function$
;
CREATE FUNCTION public.apply_google_production_reconciliation_existing(p_changes jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%rowtype;

  v_authority text;
  v_clean_key text;
  v_request_md5 text;

  v_existing_run public.dg_production_reconciliation_runs%rowtype;

  v_run_id uuid := extensions.gen_random_uuid();
  v_applied_at timestamptz := pg_catalog.clock_timestamp();

  v_change record;
  v_booking public.dg_production_bookings%rowtype;

  v_expected_date date;
  v_new_date date;

  v_classification text;

  v_applied_total integer := 0;
  v_moved integer := 0;
  v_changed integer := 0;
  v_moved_and_changed integer := 0;
  v_link_rows_updated integer := 0;
  v_link_count integer := 0;

  v_summary jsonb;
  v_audit_metadata jsonb;
begin

  -- ----------------------------------------------------------
  -- AUTHENTICATION / AUTHORIZATION
  -- ----------------------------------------------------------

  if v_actor is null then
    raise exception using
      message = 'production_reconciliation.authentication_required';
  end if;

  select *
  into v_profile
  from public.dg_user_profiles as profile
  where profile.user_id = v_actor;

  if not found
    or not v_profile.active
    or v_profile.display_name is null
    or pg_catalog.length(
         pg_catalog.btrim(v_profile.display_name)
       ) not between 1 and 500
  then
    raise exception using
      message = 'production_reconciliation.active_profile_required';
  end if;

  if not exists (
    select 1
    from public.dg_user_permissions as permission
    where permission.user_id = v_actor
      and permission.permission_key = 'production'
      and permission.access_level = 'use'
  ) then
    raise exception using
      message = 'production_reconciliation.use_permission_required';
  end if;


  -- ----------------------------------------------------------
  -- AUTHORITY GATE
  -- ----------------------------------------------------------

  select nullif(pg_catalog.btrim(s.value), '')
  into v_authority
  from public.dg_settings as s
  where s.key = 'productionScheduleAuthority';

  if v_authority is distinct from 'google' then
    raise exception using
      message = 'production_reconciliation.google_not_authoritative';
  end if;


  -- ----------------------------------------------------------
  -- REQUEST VALIDATION
  -- ----------------------------------------------------------

  if p_changes is null
    or jsonb_typeof(p_changes) <> 'array'
    or jsonb_array_length(p_changes) = 0
  then
    raise exception using
      message = 'production_reconciliation.invalid_changes';
  end if;

  if p_window_start is null
    or p_window_end is null
    or p_window_start > p_window_end
    or p_window_end - p_window_start > 366
  then
    raise exception using
      message = 'production_reconciliation.invalid_window';
  end if;

  if p_metadata is null
    or jsonb_typeof(p_metadata) <> 'object'
  then
    raise exception using
      message = 'production_reconciliation.invalid_metadata';
  end if;

  v_clean_key := nullif(pg_catalog.btrim(p_idempotency_key), '');

  if v_clean_key is null
    or pg_catalog.length(v_clean_key) > 500
  then
    raise exception using
      message = 'production_reconciliation.invalid_idempotency_key';
  end if;

  v_request_md5 := pg_catalog.md5(p_changes::text);


  -- ----------------------------------------------------------
  -- COMMAND LOCK / IDEMPOTENT REPLAY
  -- ----------------------------------------------------------

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_google_production_reconciliation_apply:'
        || v_clean_key,
      0
    )
  );

  select r.*
  into v_existing_run
  from public.dg_production_reconciliation_runs as r
  where r.source_system = 'google_calendar'
    and r.idempotency_key = v_clean_key;

  if found then

    if v_existing_run.run_type is distinct from 'apply'
      or v_existing_run.authority is distinct from 'google'
      or v_existing_run.window_start
           is distinct from p_window_start
      or v_existing_run.window_end
           is distinct from p_window_end
      or v_existing_run.metadata ->> 'request_md5'
           is distinct from v_request_md5
    then
      raise exception using
        message =
          'production_reconciliation.idempotency_conflict';
    end if;

    return jsonb_build_object(
      'status', 'already_applied',
      'run_id', v_existing_run.run_id,
      'summary', v_existing_run.summary
    );
  end if;


  -- ----------------------------------------------------------
  -- REJECT DUPLICATE IDENTITIES INSIDE APPLY PAYLOAD
  -- ----------------------------------------------------------

  if exists (
    select 1
    from (
      select
        nullif(pg_catalog.btrim(x.calendar_id), '')
          as incoming_calendar_id,
        nullif(pg_catalog.btrim(x.calendar_event_id), '')
          as incoming_event_id,
        count(*) as identity_count

      from jsonb_to_recordset(p_changes) as x(
        calendar_id text,
        calendar_event_id text,
        expected_production_date text,
        expected_title text,
        expected_shop_hours numeric,
        expected_salesperson text,
        production_date text,
        title text,
        shop_hours numeric,
        salesperson text,
        sales_order text
      )

      group by
        nullif(pg_catalog.btrim(x.calendar_id), ''),
        nullif(pg_catalog.btrim(x.calendar_event_id), '')

      having count(*) > 1
    ) as duplicate_identity
  ) then
    raise exception using
      message =
        'production_reconciliation.duplicate_input_identity';
  end if;


  -- ----------------------------------------------------------
  -- APPLY EACH APPROVED EXISTING-BOOKING CHANGE
  -- ----------------------------------------------------------

  for v_change in

    select *
    from jsonb_to_recordset(p_changes) as x(
      calendar_id text,
      calendar_event_id text,
      expected_production_date text,
      expected_title text,
      expected_shop_hours numeric,
      expected_salesperson text,
      production_date text,
      title text,
      shop_hours numeric,
      salesperson text,
      sales_order text
    )

  loop

    -- Stable identity required.

    if nullif(pg_catalog.btrim(v_change.calendar_id), '')
         is null
      or nullif(
           pg_catalog.btrim(v_change.calendar_event_id),
           ''
         ) is null
    then
      raise exception using
        message =
          'production_reconciliation.invalid_calendar_identity';
    end if;


    -- Parse dates.

    v_expected_date :=
      public.parse_production_booking_date(
        v_change.expected_production_date
      );

    v_new_date :=
      public.parse_production_booking_date(
        v_change.production_date
      );

    if v_expected_date is null
      or v_new_date is null
    then
      raise exception using
        message =
          'production_reconciliation.invalid_production_date';
    end if;


    -- Both sides must fall inside the declared reconciliation window.

    if v_expected_date < p_window_start
      or v_expected_date > p_window_end
      or v_new_date < p_window_start
      or v_new_date > p_window_end
    then
      raise exception using
        message =
          'production_reconciliation.change_outside_window';
    end if;


    -- New mutable values must be production-valid.

    if nullif(pg_catalog.btrim(v_change.title), '') is null
      or nullif(pg_catalog.btrim(v_change.salesperson), '') is null
      or v_change.shop_hours is null
      or v_change.shop_hours < 0
      or v_change.shop_hours > 99999999.99
      or v_change.shop_hours
           <> pg_catalog.trunc(v_change.shop_hours, 2)
    then
      raise exception using
        message =
          'production_reconciliation.invalid_change_values';
    end if;


    -- Serialize operations touching the same booking identity.

    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended(
        'dg_google_production_reconciliation_booking:'
          || pg_catalog.btrim(v_change.calendar_id)
          || ':'
          || pg_catalog.btrim(v_change.calendar_event_id),
        0
      )
    );


    -- Exact stable-identity lookup.

    select b.*
    into v_booking
    from public.dg_production_bookings as b
    where b.calendar_id =
            pg_catalog.btrim(v_change.calendar_id)
      and b.calendar_event_id =
            pg_catalog.btrim(v_change.calendar_event_id)
    for update;

    if not found then
      raise exception using
        message =
          'production_reconciliation.existing_booking_not_found';
    end if;


    -- Only active, uncompleted production rows may be
    -- automatically changed during the bridge.

    if v_booking.booking_kind is distinct from 'production'
      or v_booking.deleted_at is not null
      or v_booking.cancelled_at is not null
      or v_booking.completed_at is not null
      or v_booking.status is distinct from 'active'
      or v_booking.schedule_status is distinct from 'confirmed'
      or v_booking.board_visible is distinct from true
      or v_booking.locked is distinct from false
    then
      raise exception using
        message =
          'production_reconciliation.booking_requires_manual_review';
    end if;


    -- --------------------------------------------------------
    -- STALE-PREVIEW PROTECTION
    -- --------------------------------------------------------

    if public.parse_production_booking_date(
         v_booking.production_date
       ) is distinct from v_expected_date

      or v_booking.title
           is distinct from v_change.expected_title

      or v_booking.shop_hours
           is distinct from v_change.expected_shop_hours

      or v_booking.salesperson
           is distinct from v_change.expected_salesperson
    then
      raise exception using
        message =
          'production_reconciliation.stale_preview';
    end if;


    -- --------------------------------------------------------
    -- CLASSIFY REQUESTED CHANGE
    -- --------------------------------------------------------

    if v_expected_date is distinct from v_new_date
      and (
        v_change.expected_title
          is distinct from v_change.title
        or v_change.expected_shop_hours
          is distinct from v_change.shop_hours
        or v_change.expected_salesperson
          is distinct from v_change.salesperson
      )
    then
      v_classification := 'MOVED_AND_CHANGED';

    elsif v_expected_date is distinct from v_new_date then
      v_classification := 'MOVED';

    elsif
      v_change.expected_title
        is distinct from v_change.title
      or v_change.expected_shop_hours
        is distinct from v_change.shop_hours
      or v_change.expected_salesperson
        is distinct from v_change.salesperson
    then
      v_classification := 'CHANGED';

    else
      raise exception using
        message =
          'production_reconciliation.no_change';
    end if;


    -- --------------------------------------------------------
    -- IF A CALENDAR LINK EXISTS, ITS DATE MUST CURRENTLY AGREE
    -- WITH THE BOOKING BEFORE WE SILENTLY CHANGE IT.
    -- --------------------------------------------------------

    select count(*)
    into v_link_count
    from public.dg_calendar_links as l
    where l.calendar_id =
            pg_catalog.btrim(v_change.calendar_id)
      and l.calendar_event_id =
            pg_catalog.btrim(v_change.calendar_event_id)
      and public.parse_production_booking_date(
            l.production_date
          ) is distinct from v_expected_date;

    if v_link_count > 0 then
      raise exception using
        message =
          'production_reconciliation.calendar_link_state_mismatch';
    end if;


    -- --------------------------------------------------------
    -- UPDATE BOOKING
    -- --------------------------------------------------------

    update public.dg_production_bookings as b
    set
      production_date =
        pg_catalog.to_char(v_new_date, 'YYYY-MM-DD'),

      title =
        pg_catalog.btrim(v_change.title),

      shop_hours =
        v_change.shop_hours,

      salesperson =
        pg_catalog.btrim(v_change.salesperson),

      last_calendar_sync_at =
        v_applied_at,

      updated_at =
        v_applied_at,

      raw_booking =
        coalesce(b.raw_booking, '{}'::jsonb)
        || jsonb_build_object(
          'google_reconciliation_last_apply',
          jsonb_build_object(
            'run_id', v_run_id,
            'applied_at', v_applied_at,
            'authority', 'google',
            'classification', v_classification,
            'calendar_id',
              pg_catalog.btrim(v_change.calendar_id),
            'calendar_event_id',
              pg_catalog.btrim(v_change.calendar_event_id),
            'google_sales_order',
              nullif(
                pg_catalog.btrim(v_change.sales_order),
                ''
              ),
            'previous',
              jsonb_build_object(
                'production_date', v_expected_date,
                'title', v_change.expected_title,
                'shop_hours',
                  v_change.expected_shop_hours,
                'salesperson',
                  v_change.expected_salesperson
              ),
            'current',
              jsonb_build_object(
                'production_date', v_new_date,
                'title',
                  pg_catalog.btrim(v_change.title),
                'shop_hours', v_change.shop_hours,
                'salesperson',
                  pg_catalog.btrim(v_change.salesperson)
              )
          )
        )

    where b.booking_id = v_booking.booking_id;


    -- --------------------------------------------------------
    -- UPDATE EXISTING CALENDAR LINK ONLY.
    -- NEVER CREATE ONE.
    -- --------------------------------------------------------

    update public.dg_calendar_links as l
    set
      production_date =
        pg_catalog.to_char(v_new_date, 'YYYY-MM-DD'),

      salesperson =
        pg_catalog.btrim(v_change.salesperson),

      raw_link =
        coalesce(l.raw_link, '{}'::jsonb)
        || jsonb_build_object(
          'google_reconciliation_last_apply',
          jsonb_build_object(
            'run_id', v_run_id,
            'applied_at', v_applied_at,
            'authority', 'google',
            'classification', v_classification,
            'previous_production_date',
              v_expected_date,
            'current_production_date',
              v_new_date
          )
        )

    where l.calendar_id =
            pg_catalog.btrim(v_change.calendar_id)
      and l.calendar_event_id =
            pg_catalog.btrim(v_change.calendar_event_id);

    get diagnostics v_link_count = row_count;

    v_link_rows_updated :=
      v_link_rows_updated + v_link_count;


    -- --------------------------------------------------------
    -- COUNTERS
    -- --------------------------------------------------------

    v_applied_total := v_applied_total + 1;

    if v_classification = 'MOVED' then
      v_moved := v_moved + 1;

    elsif v_classification = 'CHANGED' then
      v_changed := v_changed + 1;

    elsif v_classification = 'MOVED_AND_CHANGED' then
      v_moved_and_changed :=
        v_moved_and_changed + 1;
    end if;

  end loop;


  -- ----------------------------------------------------------
  -- IMMUTABLE RUN RECORD
  -- Same transaction as the booking changes.
  -- ----------------------------------------------------------

  v_summary :=
    jsonb_build_object(
      'applied_total', v_applied_total,
      'moved', v_moved,
      'changed', v_changed,
      'moved_and_changed', v_moved_and_changed,
      'calendar_links_updated', v_link_rows_updated,
      'new_events_applied', 0,
      'missing_from_google_deleted', 0
    );

  v_audit_metadata :=
    p_metadata
    || jsonb_build_object(
      'request_md5', v_request_md5,
      'apply_scope', 'existing_bookings_only',
      'google_authoritative', true,
      'new_event_creation_allowed', false,
      'automatic_delete_allowed', false
    );

  insert into public.dg_production_reconciliation_runs (
    run_id,
    run_type,
    authority,
    window_start,
    window_end,
    actor_user_id,
    actor_display_name_snapshot,
    source_system,
    idempotency_key,
    summary,
    metadata,
    occurred_at,
    created_at
  )
  values (
    v_run_id,
    'apply',
    'google',
    p_window_start,
    p_window_end,
    v_actor,
    pg_catalog.btrim(v_profile.display_name),
    'google_calendar',
    v_clean_key,
    v_summary,
    v_audit_metadata,
    v_applied_at,
    v_applied_at
  );


  return jsonb_build_object(
    'status', 'applied',
    'run_id', v_run_id,
    'summary', v_summary
  );

end;
$function$
;
CREATE FUNCTION public.apply_google_production_reconciliation_new(p_events jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%rowtype;

  v_authority text;
  v_clean_key text;
  v_request_md5 text;

  v_existing_run
    public.dg_production_reconciliation_runs%rowtype;

  v_run_id uuid := extensions.gen_random_uuid();
  v_applied_at timestamptz :=
    pg_catalog.clock_timestamp();

  v_event record;

  v_calendar_id text;
  v_event_id text;
  v_title text;
  v_salesperson text;
  v_sales_order text;
  v_production_date date;

  v_all_job_matches integer;
  v_eligible_job_matches integer;
  v_resolved_job_id text;

  v_existing_production boolean;
  v_existing_calendar_identity boolean;
  v_existing_link_identity boolean;
  v_existing_production_link boolean;

  v_booking_id text;
  v_link_id text;

  v_linked_created integer := 0;
  v_biztrack_created integer := 0;
  v_links_created integer := 0;

  v_summary jsonb;
  v_audit_metadata jsonb;
begin

  -- ==========================================================
  -- AUTHENTICATION / AUTHORIZATION
  -- ==========================================================

  if v_actor is null then
    raise exception using
      message =
        'production_reconciliation.authentication_required';
  end if;

  select *
  into v_profile
  from public.dg_user_profiles as profile
  where profile.user_id = v_actor;

  if not found
    or not v_profile.active
    or v_profile.display_name is null
    or pg_catalog.length(
         pg_catalog.btrim(v_profile.display_name)
       ) not between 1 and 500
  then
    raise exception using
      message =
        'production_reconciliation.active_profile_required';
  end if;

  if not exists (
    select 1
    from public.dg_user_permissions as permission
    where permission.user_id = v_actor
      and permission.permission_key = 'production'
      and permission.access_level = 'use'
  ) then
    raise exception using
      message =
        'production_reconciliation.use_permission_required';
  end if;


  -- ==========================================================
  -- AUTHORITY GATE
  -- ==========================================================

  select nullif(pg_catalog.btrim(s.value), '')
  into v_authority
  from public.dg_settings as s
  where s.key = 'productionScheduleAuthority';

  if v_authority is distinct from 'google' then
    raise exception using
      message =
        'production_reconciliation.google_not_authoritative';
  end if;


  -- ==========================================================
  -- REQUEST VALIDATION
  -- ==========================================================

  if p_events is null
    or jsonb_typeof(p_events) <> 'array'
    or jsonb_array_length(p_events) = 0
  then
    raise exception using
      message =
        'production_reconciliation.invalid_events';
  end if;

  if p_window_start is null
    or p_window_end is null
    or p_window_start > p_window_end
    or p_window_end - p_window_start > 366
  then
    raise exception using
      message =
        'production_reconciliation.invalid_window';
  end if;

  if p_metadata is null
    or jsonb_typeof(p_metadata) <> 'object'
  then
    raise exception using
      message =
        'production_reconciliation.invalid_metadata';
  end if;

  v_clean_key :=
    nullif(pg_catalog.btrim(p_idempotency_key), '');

  if v_clean_key is null
    or pg_catalog.length(v_clean_key) > 500
  then
    raise exception using
      message =
        'production_reconciliation.invalid_idempotency_key';
  end if;

  v_request_md5 :=
    pg_catalog.md5(p_events::text);


  -- ==========================================================
  -- COMMAND LOCK / IDEMPOTENT REPLAY
  -- ==========================================================

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_google_production_reconciliation_apply:'
        || v_clean_key,
      0
    )
  );

  select r.*
  into v_existing_run
  from public.dg_production_reconciliation_runs as r
  where r.source_system = 'google_calendar'
    and r.idempotency_key = v_clean_key;

  if found then

    if v_existing_run.run_type
         is distinct from 'apply'
      or v_existing_run.authority
         is distinct from 'google'
      or v_existing_run.window_start
         is distinct from p_window_start
      or v_existing_run.window_end
         is distinct from p_window_end
      or v_existing_run.metadata ->> 'request_md5'
         is distinct from v_request_md5
      or v_existing_run.metadata ->> 'apply_scope'
         is distinct from 'new_events_only'
    then
      raise exception using
        message =
          'production_reconciliation.idempotency_conflict';
    end if;

    return jsonb_build_object(
      'status', 'already_applied',
      'run_id', v_existing_run.run_id,
      'summary', v_existing_run.summary
    );
  end if;


  -- ==========================================================
  -- REJECT DUPLICATE CALENDAR IDENTITIES IN PAYLOAD
  -- ==========================================================

  if exists (
    select 1
    from (
      select
        nullif(pg_catalog.btrim(x.calendar_id), '')
          as calendar_id,
        nullif(pg_catalog.btrim(x.calendar_event_id), '')
          as calendar_event_id,
        count(*) as row_count
      from jsonb_to_recordset(p_events) as x(
        calendar_id text,
        calendar_event_id text,
        production_date text,
        title text,
        shop_hours numeric,
        salesperson text,
        sales_order text
      )
      group by
        nullif(pg_catalog.btrim(x.calendar_id), ''),
        nullif(pg_catalog.btrim(x.calendar_event_id), '')
      having count(*) > 1
    ) duplicate_identity
  ) then
    raise exception using
      message =
        'production_reconciliation.duplicate_input_identity';
  end if;


  -- ==========================================================
  -- REJECT DUPLICATE VALID SALES ORDERS IN SAME PAYLOAD
  --
  -- Two different Google identities for the same Sales Order
  -- must be reviewed rather than silently creating two rows.
  -- ==========================================================

  if exists (
    select 1
    from (
      select
        pg_catalog.btrim(x.sales_order)
          as sales_order,
        count(*) as row_count
      from jsonb_to_recordset(p_events) as x(
        calendar_id text,
        calendar_event_id text,
        production_date text,
        title text,
        shop_hours numeric,
        salesperson text,
        sales_order text
      )
      where nullif(
              pg_catalog.btrim(x.sales_order),
              ''
            ) ~ '^[0-9]+$'
      group by pg_catalog.btrim(x.sales_order)
      having count(*) > 1
    ) duplicate_sales_order
  ) then
    raise exception using
      message =
        'production_reconciliation.duplicate_input_sales_order';
  end if;


  -- ==========================================================
  -- APPLY EACH NEW GOOGLE EVENT
  -- ==========================================================

  for v_event in

    select *
    from jsonb_to_recordset(p_events) as x(
      calendar_id text,
      calendar_event_id text,
      production_date text,
      title text,
      shop_hours numeric,
      salesperson text,
      sales_order text
    )
    order by
      calendar_id,
      calendar_event_id

  loop

    v_calendar_id :=
      nullif(pg_catalog.btrim(v_event.calendar_id), '');

    v_event_id :=
      nullif(
        pg_catalog.btrim(v_event.calendar_event_id),
        ''
      );

    v_title :=
      nullif(pg_catalog.btrim(v_event.title), '');

    v_salesperson :=
      nullif(
        pg_catalog.btrim(v_event.salesperson),
        ''
      );

    v_sales_order :=
      nullif(
        pg_catalog.btrim(v_event.sales_order),
        ''
      );

    v_production_date :=
      public.parse_production_booking_date(
        v_event.production_date
      );


    -- --------------------------------------------------------
    -- BASIC PRODUCTION VALIDATION
    -- --------------------------------------------------------

    if v_calendar_id is null
      or v_event_id is null
    then
      raise exception using
        message =
          'production_reconciliation.invalid_calendar_identity';
    end if;

    if v_production_date is null then
      raise exception using
        message =
          'production_reconciliation.invalid_production_date';
    end if;

    if v_production_date < p_window_start
      or v_production_date > p_window_end
    then
      raise exception using
        message =
          'production_reconciliation.change_outside_window';
    end if;

    if v_title is null
      or v_salesperson is null
      or v_event.shop_hours is null
      or v_event.shop_hours < 0
      or v_event.shop_hours > 99999999.99
      or v_event.shop_hours
           <> pg_catalog.trunc(v_event.shop_hours, 2)
    then
      raise exception using
        message =
          'production_reconciliation.invalid_change_values';
    end if;

    if v_sales_order is null
      or v_sales_order !~ '^[0-9]+$'
    then
      raise exception using
        message =
          'production_reconciliation.new_event_requires_manual_review';
    end if;


    -- --------------------------------------------------------
    -- SERIALIZE THIS GOOGLE IDENTITY
    -- --------------------------------------------------------

    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended(
        'dg_google_production_reconciliation_booking:'
          || v_calendar_id
          || ':'
          || v_event_id,
        0
      )
    );


    -- --------------------------------------------------------
    -- SERIALIZE THIS SALES ORDER
    --
    -- Prevents two concurrent NEW-event runs from creating
    -- separate production rows for the same Sales Order.
    -- --------------------------------------------------------

    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended(
        'dg_google_production_reconciliation_sales_order:'
          || v_sales_order,
        0
      )
    );


    -- --------------------------------------------------------
    -- STABLE CALENDAR IDENTITY MUST STILL BE NEW
    -- --------------------------------------------------------

    select exists (
      select 1
      from public.dg_production_bookings as b
      where b.calendar_id = v_calendar_id
        and b.calendar_event_id = v_event_id
    )
    into v_existing_calendar_identity;

    if v_existing_calendar_identity then
      raise exception using
        message =
          'production_reconciliation.stale_preview';
    end if;

    select exists (
      select 1
      from public.dg_calendar_links as l
      where l.calendar_id = v_calendar_id
        and l.calendar_event_id = v_event_id
    )
    into v_existing_link_identity;

    if v_existing_link_identity then
      raise exception using
        message =
          'production_reconciliation.new_event_requires_manual_review';
    end if;


    -- --------------------------------------------------------
    -- RE-RESOLVE dg_jobs AT APPLY TIME
    --
    -- Normalization accepted earlier:
    --   1498270
    --   SO# 1498270
    --   so# 1498270
    -- all normalize to 1498270.
    -- --------------------------------------------------------

    select count(*)
    into v_all_job_matches
    from public.dg_jobs as j
    where (
      case
        when pg_catalog.btrim(j.job_id)
               ~ '^[0-9]+$'
          then pg_catalog.btrim(j.job_id)

        when pg_catalog.btrim(j.job_id)
               ~* '^SO#[[:space:]]*[0-9]+$'
          then regexp_replace(
            pg_catalog.btrim(j.job_id),
            '^SO#[[:space:]]*',
            '',
            'i'
          )

        else null
      end
    ) = v_sales_order;


    select count(*)
    into v_eligible_job_matches
    from public.dg_jobs as j
    where (
      case
        when pg_catalog.btrim(j.job_id)
               ~ '^[0-9]+$'
          then pg_catalog.btrim(j.job_id)

        when pg_catalog.btrim(j.job_id)
               ~* '^SO#[[:space:]]*[0-9]+$'
          then regexp_replace(
            pg_catalog.btrim(j.job_id),
            '^SO#[[:space:]]*',
            '',
            'i'
          )

        else null
      end
    ) = v_sales_order
      and j.active = 'Yes'
      and j.status is null;


    v_resolved_job_id := null;

    if v_eligible_job_matches = 1 then

      select j.job_id
      into v_resolved_job_id
      from public.dg_jobs as j
      where (
        case
          when pg_catalog.btrim(j.job_id)
                 ~ '^[0-9]+$'
            then pg_catalog.btrim(j.job_id)

          when pg_catalog.btrim(j.job_id)
                 ~* '^SO#[[:space:]]*[0-9]+$'
            then regexp_replace(
              pg_catalog.btrim(j.job_id),
              '^SO#[[:space:]]*',
              '',
              'i'
            )

          else null
        end
      ) = v_sales_order
        and j.active = 'Yes'
        and j.status is null
      order by j.job_id
      limit 1;

    elsif v_eligible_job_matches > 1 then

      raise exception using
        message =
          'production_reconciliation.new_event_requires_manual_review';

    elsif v_all_job_matches > 0 then

      -- Matching archived/inactive dg_jobs row.
      raise exception using
        message =
          'production_reconciliation.new_event_requires_manual_review';

    end if;


    -- --------------------------------------------------------
    -- SALES ORDER MUST NOT ALREADY HAVE A NON-CANCELLED
    -- PRODUCTION BOOKING UNDER ANOTHER GOOGLE IDENTITY.
    -- --------------------------------------------------------

    select exists (
      select 1
      from public.dg_production_bookings as b
      where b.booking_kind = 'production'
        and b.cancelled_at is null
        and b.deleted_at is null
        and (
          case
            when pg_catalog.btrim(
                   coalesce(b.job_id, '')
                 ) ~ '^[0-9]+$'
              then pg_catalog.btrim(b.job_id)

            when pg_catalog.btrim(
                   coalesce(b.job_id, '')
                 ) ~* '^SO#[[:space:]]*[0-9]+$'
              then regexp_replace(
                pg_catalog.btrim(b.job_id),
                '^SO#[[:space:]]*',
                '',
                'i'
              )

            else
              nullif(
                pg_catalog.btrim(
                  coalesce(
                    b.raw_booking ->> 'google_sales_order',
                    b.raw_booking ->> 'salesOrder',
                    b.raw_booking
                      ->> 'cutover_google_sales_order'
                  )
                ),
                ''
              )
          end
        ) = v_sales_order
    )
    into v_existing_production;

    if v_existing_production then
      raise exception using
        message =
          'production_reconciliation.new_event_requires_manual_review';
    end if;


    -- --------------------------------------------------------
    -- EXTRA LINK-ONLY DUPLICATE PROTECTION FOR LINKED JOBS
    --
    -- If an existing production calendar link is already tied
    -- to this job but its booking is missing, stop for review.
    -- --------------------------------------------------------

    v_existing_production_link := false;

    if v_resolved_job_id is not null then

      select exists (
        select 1
        from public.dg_calendar_links as l
        where l.job_id = v_resolved_job_id
          and l.calendar_type = 'production'
      )
      into v_existing_production_link;

      if v_existing_production_link then
        raise exception using
          message =
            'production_reconciliation.new_event_requires_manual_review';
      end if;

    end if;


    -- ========================================================
    -- PATH A: LINKED EXISTING dg_jobs JOB
    -- ========================================================

    if v_resolved_job_id is not null then

      v_booking_id :=
        'event:' || v_event_id;

      v_link_id :=
        'job-event:'
        || v_resolved_job_id
        || ':'
        || v_event_id;


      -- Primary-key collisions under another Calendar identity
      -- require manual review, not silent remapping.

      if exists (
        select 1
        from public.dg_production_bookings as b
        where b.booking_id = v_booking_id
      ) then
        raise exception using
          message =
            'production_reconciliation.new_event_requires_manual_review';
      end if;

      if exists (
        select 1
        from public.dg_calendar_links as l
        where l.link_id = v_link_id
      ) then
        raise exception using
          message =
            'production_reconciliation.new_event_requires_manual_review';
      end if;


      insert into public.dg_production_bookings (
        booking_id,
        job_id,
        calendar_id,
        calendar_event_id,
        title,
        production_date,
        start_time,
        end_time,
        shop_hours,
        salesperson,
        status,
        source,
        created_at,
        updated_at,
        mirrored_at,
        raw_booking,
        schedule_status,
        booking_kind,
        board_visible,
        all_day,
        calendar_sync_state,
        last_calendar_sync_at,
        locked,
        lock_reason,
        completed_at,
        cancelled_at,
        deleted_at,
        source_system
      )
      values (
        v_booking_id,
        v_resolved_job_id,
        v_calendar_id,
        v_event_id,
        v_title,
        pg_catalog.to_char(
          v_production_date,
          'YYYY-MM-DD'
        ),
        null,
        null,
        v_event.shop_hours,
        v_salesperson,
        'active',
        'calendar-import-manual',
        v_applied_at,
        v_applied_at,
        v_applied_at,

        jsonb_build_object(
          'origin',
            'google_bridge_linked_job',

          'google_sales_order',
            v_sales_order,

          'google_production_authoritative',
            true,

          'google_reconciliation_created',
            jsonb_build_object(
              'run_id', v_run_id,
              'created_at', v_applied_at,
              'authority', 'google',
              'classification', 'NEW_LINKED_JOB',
              'calendar_id', v_calendar_id,
              'calendar_event_id', v_event_id,
              'resolved_job_id', v_resolved_job_id,
              'sales_order', v_sales_order
            )
        ),

        'confirmed',
        'production',
        true,
        true,
        'linked',
        v_applied_at,
        false,
        null,

        case
          when v_production_date < date '2026-08-13'
            then v_applied_at
          else null
        end,

        null,
        null,
        'doorgo'
      );


      insert into public.dg_calendar_links (
        link_id,
        job_id,
        calendar_id,
        calendar_event_id,
        calendar_type,
        source,
        salesperson,
        production_date,
        created_at,
        updated_at,
        mirrored_at,
        raw_link
      )
      values (
        v_link_id,
        v_resolved_job_id,
        v_calendar_id,
        v_event_id,
        'production',
        'calendar-import-manual',
        v_salesperson,
        pg_catalog.to_char(
          v_production_date,
          'YYYY-MM-DD'
        ),
        v_applied_at,
        v_applied_at,
        v_applied_at,

        jsonb_build_object(
          'google_sales_order',
            v_sales_order,

          'google_reconciliation_created',
            jsonb_build_object(
              'run_id', v_run_id,
              'created_at', v_applied_at,
              'authority', 'google',
              'classification', 'NEW_LINKED_JOB'
            )
        )
      );

      v_linked_created :=
        v_linked_created + 1;

      v_links_created :=
        v_links_created + 1;


    -- ========================================================
    -- PATH B: BIZTRACK-ONLY
    --
    -- No dg_jobs row matched at all.
    -- No fake job.
    -- No calendar link.
    -- ========================================================

    else

      v_booking_id :=
        'biztrack-event-v2:'
        || pg_catalog.md5(
             v_calendar_id
             || ':'
             || v_event_id
           );


      if exists (
        select 1
        from public.dg_production_bookings as b
        where b.booking_id = v_booking_id
      ) then
        raise exception using
          message =
            'production_reconciliation.new_event_requires_manual_review';
      end if;


      insert into public.dg_production_bookings (
        booking_id,
        job_id,
        calendar_id,
        calendar_event_id,
        title,
        production_date,
        start_time,
        end_time,
        shop_hours,
        salesperson,
        status,
        source,
        created_at,
        updated_at,
        mirrored_at,
        raw_booking,
        schedule_status,
        booking_kind,
        board_visible,
        all_day,
        calendar_sync_state,
        last_calendar_sync_at,
        locked,
        lock_reason,
        completed_at,
        cancelled_at,
        deleted_at,
        source_system
      )
      values (
        v_booking_id,
        null,
        v_calendar_id,
        v_event_id,
        v_title,
        pg_catalog.to_char(
          v_production_date,
          'YYYY-MM-DD'
        ),
        null,
        null,
        v_event.shop_hours,
        v_salesperson,
        'active',
        'calendar-import-biztrack-only',
        v_applied_at,
        v_applied_at,
        v_applied_at,

        jsonb_build_object(
          'origin',
            'google_bridge_biztrack_only',

          'salesOrder',
            v_sales_order,

          'google_sales_order',
            v_sales_order,

          'google_production_authoritative',
            true,

          'booking_id_scheme',
            'biztrack-event-v2:md5(calendar_id:calendar_event_id)',

          'google_reconciliation_created',
            jsonb_build_object(
              'run_id', v_run_id,
              'created_at', v_applied_at,
              'authority', 'google',
              'classification', 'NEW_BIZTRACK_ONLY',
              'calendar_id', v_calendar_id,
              'calendar_event_id', v_event_id,
              'sales_order', v_sales_order
            )
        ),

        'confirmed',
        'production',
        true,
        true,
        'linked',
        v_applied_at,
        false,
        null,

        case
          when v_production_date < date '2026-08-13'
            then v_applied_at
          else null
        end,

        null,
        null,
        'biztrack'
      );

      v_biztrack_created :=
        v_biztrack_created + 1;

    end if;

  end loop;


  -- ==========================================================
  -- IMMUTABLE RECONCILIATION-RUN AUDIT
  -- SAME TRANSACTION AS CREATION
  -- ==========================================================

  v_summary :=
    jsonb_build_object(
      'applied_total',
        v_linked_created + v_biztrack_created,

      'moved', 0,
      'changed', 0,
      'moved_and_changed', 0,

      'new_events_applied',
        v_linked_created + v_biztrack_created,

      'new_linked_jobs_created',
        v_linked_created,

      'new_biztrack_only_created',
        v_biztrack_created,

      'calendar_links_created',
        v_links_created,

      'calendar_links_updated', 0,

      'missing_from_google_deleted', 0
    );


  v_audit_metadata :=
    p_metadata
    || jsonb_build_object(
      'request_md5',
        v_request_md5,

      'apply_scope',
        'new_events_only',

      'google_authoritative',
        true,

      'new_event_creation_allowed',
        true,

      'manual_review_automatic_creation_allowed',
        false,

      'fake_job_creation_allowed',
        false,

      'automatic_delete_allowed',
        false,

      'biztrack_booking_id_scheme',
        'biztrack-event-v2:md5(calendar_id:calendar_event_id)'
    );


  insert into public.dg_production_reconciliation_runs (
    run_id,
    run_type,
    authority,
    window_start,
    window_end,
    actor_user_id,
    actor_display_name_snapshot,
    source_system,
    idempotency_key,
    summary,
    metadata,
    occurred_at,
    created_at
  )
  values (
    v_run_id,
    'apply',
    'google',
    p_window_start,
    p_window_end,
    v_actor,
    pg_catalog.btrim(v_profile.display_name),
    'google_calendar',
    v_clean_key,
    v_summary,
    v_audit_metadata,
    v_applied_at,
    v_applied_at
  );


  return jsonb_build_object(
    'status', 'applied',
    'run_id', v_run_id,
    'summary', v_summary
  );

end;
$function$
;
CREATE FUNCTION public.assign_current_fulfillment_portion()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_portion public.dg_fulfillment_order_portions%ROWTYPE;v_primary text;v_item public.dg_calendar_items%ROWTYPE;
BEGIN
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=NEW.item_id FOR UPDATE;
  IF NOT FOUND OR v_item.deleted_at IS NOT NULL OR v_item.completed_at IS NOT NULL OR v_item.item_type NOT IN('delivery','customer_pickup') THEN RETURN NEW;END IF;
  SELECT * INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.portion_id=NEW.portion_id AND p.deleted_at IS NULL;
  IF NOT FOUND THEN RETURN NEW;END IF;
  IF v_item.current_portion_id IS NOT NULL AND v_item.current_portion_id<>v_portion.portion_id THEN RAISE EXCEPTION USING MESSAGE='fulfillment.one_order_per_item';END IF;
  SELECT j.biztrack_sales_order INTO v_primary FROM public.dg_native_jobs j WHERE j.internal_job_id=v_portion.linked_internal_job_id;
  UPDATE public.dg_calendar_items SET current_portion_id=v_portion.portion_id,order_family_key=v_portion.family_key,sales_order=v_portion.sales_order,
    linked_internal_job_id=CASE WHEN v_portion.sales_order=v_primary THEN v_portion.linked_internal_job_id ELSE NULL END
  WHERE item_id=NEW.item_id;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.assign_native_production_job_link()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NEW.linked_internal_job_id IS NULL
    AND NEW.booking_kind='production'
    AND NEW.job_id IS NOT NULL
    AND NEW.source IS DISTINCT FROM 'DoorGo Calendar'
  THEN
    SELECT j.internal_job_id INTO NEW.linked_internal_job_id
    FROM public.dg_native_jobs j
    WHERE j.visible_identifier=NEW.job_id AND j.archived_at IS NULL;
  END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.assign_production_booking_day_order()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
DECLARE v_date date;v_order bigint;
BEGIN
  v_date:=public.parse_production_booking_date(NEW.production_date);
  IF TG_OP='INSERT' OR NEW.day_order IS NULL OR (NEW.production_date IS DISTINCT FROM OLD.production_date AND NEW.day_order IS NOT DISTINCT FROM OLD.day_order) THEN
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
    SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(
      SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date AND b.booking_id IS DISTINCT FROM NEW.booking_id
      UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL)x;
    NEW.day_order:=v_order;
  END IF;RETURN NEW;
END; $function$
;
CREATE FUNCTION public.calendar_complete_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date)
 RETURNS TABLE(event_id uuid, booking_id text, production_date date, previous_completed_at timestamp with time zone, resulting_completed_at timestamp with time zone, occurred_at timestamp with time zone, action_type text, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_existing public.dg_production_booking_completion_events%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_event_id uuid := extensions.gen_random_uuid();
  v_occurred_at timestamptz;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND
    OR NOT v_profile.active
    OR v_profile.display_name IS NULL
    OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM public.dg_user_permissions AS permission
      WHERE permission.user_id = v_actor
        AND permission.permission_key = 'calendar'
        AND permission.access_level = 'use'
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.permission_required';
  END IF;

  IF p_command_id IS NULL
    OR p_booking_id IS NULL
    OR p_expected_production_date IS NULL
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_request';
  END IF;

  IF p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
    OR pg_catalog.length(p_booking_id) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_booking_id';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_completion_command:' || p_command_id::text,
      0
    )
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_move_booking:' || p_booking_id,
      0
    )
  );

  SELECT *
    INTO v_existing
    FROM public.dg_production_booking_completion_events AS completion_event
    WHERE completion_event.command_id = p_command_id;

  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor
      OR v_existing.booking_id IS DISTINCT FROM p_booking_id
      OR v_existing.production_date IS DISTINCT FROM p_expected_production_date
      OR v_existing.action_type IS DISTINCT FROM 'completed'
      OR v_existing.previous_completed_at IS NOT NULL
      OR v_existing.resulting_completed_at IS NULL
      OR v_existing.reopen_reason IS NOT NULL
    THEN
      RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.command_uuid_collision';
    END IF;

    RETURN QUERY
    SELECT
      v_existing.event_id,
      v_existing.booking_id,
      v_existing.production_date,
      v_existing.previous_completed_at,
      v_existing.resulting_completed_at,
      v_existing.occurred_at,
      v_existing.action_type,
      'completed'::text;
    RETURN;
  END IF;

  SELECT *
    INTO v_booking
    FROM public.dg_production_bookings AS booking
    WHERE booking.booking_id = p_booking_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.not_found';
  END IF;

  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.stale_booking';
  END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production'
    OR v_booking.deleted_at IS NOT NULL
    OR v_booking.cancelled_at IS NOT NULL
    OR v_booking.status IS DISTINCT FROM 'active'
    OR v_booking.schedule_status IS DISTINCT FROM 'confirmed'
    OR v_booking.board_visible IS NOT DISTINCT FROM false
    OR v_booking.locked IS NOT DISTINCT FROM true
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_booking.completed_at IS NOT NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.already_completed';
  END IF;

  v_occurred_at := pg_catalog.clock_timestamp();

  UPDATE public.dg_production_bookings AS booking
  SET completed_at = v_occurred_at
  WHERE booking.booking_id = p_booking_id;

  INSERT INTO public.dg_production_booking_completion_events (
    event_id,
    command_id,
    booking_id,
    production_date,
    action_type,
    actor_user_id,
    actor_display_name_snapshot,
    occurred_at,
    previous_completed_at,
    resulting_completed_at,
    reopen_reason,
    created_at
  ) VALUES (
    v_event_id,
    p_command_id,
    p_booking_id,
    v_current_date,
    'completed',
    v_actor,
    pg_catalog.btrim(v_profile.display_name),
    v_occurred_at,
    NULL,
    v_occurred_at,
    NULL,
    v_occurred_at
  );

  RETURN QUERY
  SELECT
    v_event_id,
    p_booking_id,
    v_current_date,
    NULL::timestamptz,
    v_occurred_at,
    v_occurred_at,
    'completed'::text,
    'completed'::text;
END;
END;
$function$
;
CREATE FUNCTION public.calendar_item_edit_snapshot(p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE actor uuid:=public.dg_calendar_require_use(false); b public.dg_production_bookings%ROWTYPE; i public.dg_calendar_items%ROWTYPE; j public.dg_native_jobs%ROWTYPE; jid uuid; result jsonb;
BEGIN
 IF p_key LIKE 'item:%' THEN
  SELECT * INTO i FROM public.dg_calendar_items WHERE item_id=substring(p_key FROM 6)::uuid AND deleted_at IS NULL;
  IF NOT FOUND OR i.item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION 'calendar_edit.not_found'; END IF;
  jid:=i.linked_internal_job_id;
  result:=jsonb_build_object('key',p_key,'kind',i.item_type,'revision',i.revision,'dayOrder',i.day_order,'name',i.customer_name,'salesOrder',i.sales_order,'salesperson',i.salesperson,'date',i.scheduled_date,'timing',i.timing,'fulfillmentNote',i.fulfillment_note,'identityReadOnly',i.current_portion_id IS NOT NULL,'completed',i.completed_at IS NOT NULL);
 ELSE
  SELECT * INTO b FROM public.dg_production_bookings WHERE booking_id=p_key AND deleted_at IS NULL AND cancelled_at IS NULL AND status='active' AND schedule_status='confirmed' AND booking_kind='production';
  IF NOT FOUND THEN RAISE EXCEPTION 'calendar_edit.not_found'; END IF;
  jid:=b.linked_internal_job_id;
  result:=jsonb_build_object('key',p_key,'kind','production','updatedAt',b.updated_at,'dayOrder',b.day_order,'name',b.title,'salesOrder',b.job_id,'salesperson',b.salesperson,'shopHours',b.shop_hours,'date',public.parse_production_booking_date(b.production_date),'identityReadOnly',false,'completed',b.completed_at IS NOT NULL OR b.locked IS TRUE);
 END IF;
 IF jid IS NOT NULL THEN
  SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=jid AND archived_at IS NULL;
  IF NOT FOUND THEN RAISE EXCEPTION 'calendar_edit.job_not_found'; END IF;
  result:=result||jsonb_build_object('linkedJobId',jid,'jobRevision',j.revision,'name',j.customer);
  IF p_key NOT LIKE 'item:%' THEN result:=result||jsonb_build_object('salesOrder',j.biztrack_sales_order,'salesperson',j.salesperson,'shopHours',j.shop_hours,'identityReadOnly',(j.origin='legacy_transfer' AND j.legacy_identifier_kind='biztrack_sales_order') OR EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE linked_internal_job_id=jid AND deleted_at IS NULL));
  ELSE result:=result||jsonb_build_object('fulfillmentNote',j.notes); END IF;
 END IF;
 RETURN result;
END;$function$
;
CREATE FUNCTION public.calendar_linked_fulfillment_notes(p_internal_job_ids uuid[])
 RETURNS TABLE(internal_job_id uuid, notes text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=auth.uid();
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE='calendar_item.authentication_required';
  END IF;
  PERFORM public.dg_require_business_access();
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true) THEN
    RAISE EXCEPTION USING MESSAGE='calendar_item.active_profile_required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions p
    WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level IN ('view','use')
  ) THEN
    RAISE EXCEPTION USING MESSAGE='calendar_item.permission_required';
  END IF;

  IF p_internal_job_ids IS NULL THEN
    RETURN;
  END IF;

  RETURN QUERY
  SELECT job.internal_job_id, job.notes
  FROM public.dg_native_jobs job
  WHERE job.internal_job_id = ANY(p_internal_job_ids)
    AND job.archived_at IS NULL
    AND EXISTS (
      SELECT 1
      FROM public.dg_calendar_items item
      WHERE item.linked_internal_job_id = job.internal_job_id
        AND item.item_type IN ('delivery', 'customer_pickup')
        AND item.deleted_at IS NULL
    );
END;
$function$
;
CREATE FUNCTION public.calendar_place_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean)
 RETURNS TABLE(move_id uuid, booking_id text, previous_production_date date, new_production_date date, previous_day_order bigint, new_day_order bigint, shop_hours numeric, moved_at timestamp with time zone, action_type text, destination_was_closed boolean, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid();v_profile public.dg_user_profiles%ROWTYPE;v_booking public.dg_production_bookings%ROWTYPE;v_native public.dg_native_jobs%ROWTYPE;
  v_current date;v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();v_move_id uuid:=extensions.gen_random_uuid();v_closed boolean:=false;v_action text;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_placement.authentication_required';END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles p WHERE p.user_id=v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE='production_placement.active_profile_required';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key = 'calendar' AND p.access_level='use') OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level='use') THEN RAISE EXCEPTION USING MESSAGE='production_placement.permission_required';END IF;
  IF p_command_id IS NULL OR p_booking_id IS NULL OR p_expected_production_date IS NOT DISTINCT FROM p_destination_production_date OR NULLIF(pg_catalog.btrim(p_backdate_reason),'') IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='production_placement.invalid_request';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_command:'||p_command_id::text,0));
  IF EXISTS(SELECT 1 FROM public.dg_production_booking_moves m WHERE m.command_id=p_command_id)THEN RAISE EXCEPTION USING MESSAGE='production_placement.command_uuid_collision';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_booking:'||p_booking_id,0));
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.booking_id=p_booking_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='production_placement.not_found';END IF;
  v_current:=public.parse_production_booking_date(v_booking.production_date);
  IF v_current IS DISTINCT FROM p_expected_production_date THEN RAISE EXCEPTION USING MESSAGE='production_placement.stale_booking';END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production' OR v_booking.deleted_at IS NOT NULL OR v_booking.cancelled_at IS NOT NULL OR v_booking.status IS DISTINCT FROM 'active' OR v_booking.schedule_status IS DISTINCT FROM 'confirmed' OR v_booking.board_visible IS NOT DISTINCT FROM false OR v_booking.locked IS NOT DISTINCT FROM true OR v_booking.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='production_placement.ineligible_booking';END IF;
  SELECT * INTO v_native FROM public.dg_native_jobs j WHERE j.visible_identifier=v_booking.job_id AND j.archived_at IS NULL FOR UPDATE;
  IF p_destination_production_date IS NOT NULL THEN SELECT EXISTS(SELECT 1 FROM public.dg_daily_capacity c WHERE c.production_date=p_destination_production_date AND c.is_closed=true) INTO v_closed;IF v_closed AND p_closed_date_override_acknowledged IS DISTINCT FROM true THEN RAISE EXCEPTION USING MESSAGE='production_placement.closed_date_override_required';END IF;END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_destination_production_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_destination_production_date AND b.booking_id<>p_booking_id AND b.deleted_at IS NULL AND b.cancelled_at IS NULL UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_destination_production_date AND i.deleted_at IS NULL)x;
  UPDATE public.dg_production_bookings SET production_date=CASE WHEN p_destination_production_date IS NULL THEN NULL ELSE p_destination_production_date::text END,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE dg_production_bookings.booking_id=p_booking_id;
  IF v_native.internal_job_id IS NOT NULL THEN UPDATE public.dg_native_jobs SET shop_date=p_destination_production_date,shop_date_source=CASE WHEN p_destination_production_date IS NULL THEN NULL ELSE 'Manual' END,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE internal_job_id=v_native.internal_job_id;END IF;
  v_action:=CASE WHEN p_destination_production_date IS NULL THEN 'unschedule' WHEN v_current IS NULL THEN 'schedule' ELSE 'reschedule' END;
  INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
  VALUES(v_move_id,p_command_id,p_booking_id,v_current,p_destination_production_date,v_booking.shop_hours,v_actor,pg_catalog.btrim(v_profile.display_name),v_now,v_booking.updated_at,true,'doorgo_native',v_now,v_action,NULL,v_closed,v_closed);
  RETURN QUERY SELECT v_move_id,p_booking_id,v_current,p_destination_production_date,v_booking.day_order,v_order,v_booking.shop_hours::numeric(10,2),v_now,v_action,v_closed,'moved'::text;
END;
END;
$function$
;
CREATE FUNCTION public.calendar_reopen_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text)
 RETURNS TABLE(event_id uuid, booking_id text, production_date date, previous_completed_at timestamp with time zone, resulting_completed_at timestamp with time zone, occurred_at timestamp with time zone, action_type text, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_reason text := NULLIF(pg_catalog.btrim(p_reason), '');
  v_existing public.dg_production_booking_completion_events%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_event_id uuid := extensions.gen_random_uuid();
  v_occurred_at timestamptz;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND
    OR NOT v_profile.active
    OR v_profile.display_name IS NULL
    OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM public.dg_user_permissions AS permission
      WHERE permission.user_id = v_actor
        AND permission.permission_key = 'calendar'
        AND permission.access_level = 'use'
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.permission_required';
  END IF;

  IF p_command_id IS NULL
    OR p_booking_id IS NULL
    OR p_expected_production_date IS NULL
    OR p_expected_completed_at IS NULL
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_request';
  END IF;

  IF p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
    OR pg_catalog.length(p_booking_id) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_booking_id';
  END IF;

  IF v_reason IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.reason_required';
  END IF;
  IF pg_catalog.length(v_reason) > 500 THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_reason';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_completion_command:' || p_command_id::text,
      0
    )
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_move_booking:' || p_booking_id,
      0
    )
  );

  SELECT *
    INTO v_existing
    FROM public.dg_production_booking_completion_events AS completion_event
    WHERE completion_event.command_id = p_command_id;

  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor
      OR v_existing.booking_id IS DISTINCT FROM p_booking_id
      OR v_existing.production_date IS DISTINCT FROM p_expected_production_date
      OR v_existing.action_type IS DISTINCT FROM 'reopened'
      OR v_existing.previous_completed_at IS DISTINCT FROM p_expected_completed_at
      OR v_existing.resulting_completed_at IS NOT NULL
      OR v_existing.reopen_reason IS DISTINCT FROM v_reason
    THEN
      RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.command_uuid_collision';
    END IF;

    RETURN QUERY
    SELECT
      v_existing.event_id,
      v_existing.booking_id,
      v_existing.production_date,
      v_existing.previous_completed_at,
      v_existing.resulting_completed_at,
      v_existing.occurred_at,
      v_existing.action_type,
      'reopened'::text;
    RETURN;
  END IF;

  SELECT *
    INTO v_booking
    FROM public.dg_production_bookings AS booking
    WHERE booking.booking_id = p_booking_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.not_found';
  END IF;

  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.stale_booking';
  END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production'
    OR v_booking.deleted_at IS NOT NULL
    OR v_booking.cancelled_at IS NOT NULL
    OR v_booking.status IS DISTINCT FROM 'active'
    OR v_booking.schedule_status IS DISTINCT FROM 'confirmed'
    OR v_booking.board_visible IS NOT DISTINCT FROM false
    OR v_booking.locked IS NOT DISTINCT FROM true
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_booking.completed_at IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.not_completed';
  END IF;
  IF v_booking.completed_at IS DISTINCT FROM p_expected_completed_at THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.stale_booking';
  END IF;

  v_occurred_at := pg_catalog.clock_timestamp();

  UPDATE public.dg_production_bookings AS booking
  SET completed_at = NULL
  WHERE booking.booking_id = p_booking_id;

  INSERT INTO public.dg_production_booking_completion_events (
    event_id,
    command_id,
    booking_id,
    production_date,
    action_type,
    actor_user_id,
    actor_display_name_snapshot,
    occurred_at,
    previous_completed_at,
    resulting_completed_at,
    reopen_reason,
    created_at
  ) VALUES (
    v_event_id,
    p_command_id,
    p_booking_id,
    v_current_date,
    'reopened',
    v_actor,
    pg_catalog.btrim(v_profile.display_name),
    v_occurred_at,
    v_booking.completed_at,
    NULL,
    v_reason,
    v_occurred_at
  );

  RETURN QUERY
  SELECT
    v_event_id,
    p_booking_id,
    v_current_date,
    v_booking.completed_at,
    NULL::timestamptz,
    v_occurred_at,
    'reopened'::text,
    'reopened'::text;
END;
END;
$function$
;
CREATE FUNCTION public.calendar_reorder_production_day(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[])
 RETURNS TABLE(booking_id text, day_order bigint, updated_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_current_ids text[];
  v_distinct_count bigint;
  v_changed_at timestamptz := pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.authentication_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor AND profile.active = true
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.active_profile_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'calendar'
      AND permission.access_level = 'use'
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.permission_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'calendar'
      AND permission.access_level = 'use'
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.permission_required'; END IF;
  IF p_production_date IS NULL OR p_expected_booking_ids IS NULL OR p_ordered_booking_ids IS NULL
  THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.invalid_request'; END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('dg_production_day_order:' || p_production_date::text, 0)
  );
  PERFORM 1 FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_production_date
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL AND booking.cancelled_at IS NULL
    AND booking.status = 'active' AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false
  FOR UPDATE;

  SELECT COALESCE(pg_catalog.array_agg(booking.booking_id ORDER BY booking.day_order, booking.title ASC NULLS LAST, booking.booking_id), ARRAY[]::text[])
    INTO v_current_ids
  FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_production_date
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL AND booking.cancelled_at IS NULL
    AND booking.status = 'active' AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false;

  IF v_current_ids IS DISTINCT FROM p_expected_booking_ids
  THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.stale_day'; END IF;
  SELECT pg_catalog.count(DISTINCT item) INTO v_distinct_count
  FROM pg_catalog.unnest(p_ordered_booking_ids) AS requested(item);
  IF pg_catalog.cardinality(p_ordered_booking_ids) <> pg_catalog.cardinality(v_current_ids)
    OR v_distinct_count <> pg_catalog.cardinality(v_current_ids)
    OR NOT (p_ordered_booking_ids @> v_current_ids AND v_current_ids @> p_ordered_booking_ids)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.invalid_order'; END IF;

  UPDATE public.dg_production_bookings AS booking
  SET day_order = requested.ordinality * 1024,
      updated_at = v_changed_at
  FROM pg_catalog.unnest(p_ordered_booking_ids) WITH ORDINALITY AS requested(booking_id, ordinality)
  WHERE booking.booking_id = requested.booking_id;

  RETURN QUERY
  SELECT booking.booking_id, booking.day_order, booking.updated_at
  FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_production_date
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL AND booking.cancelled_at IS NULL
    AND booking.status = 'active' AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false
  ORDER BY booking.day_order, booking.title ASC NULLS LAST, booking.booking_id;
END;
END;
$function$
;
CREATE FUNCTION public.calendar_reorder_production_needs_attention(p_expected_booking_ids text[], p_ordered_booking_ids text[])
 RETURNS TABLE(booking_id text, day_order bigint, updated_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid(); v_current_ids text[]; v_distinct_count bigint; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true)
  THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key = 'calendar' AND p.access_level='use')
    OR NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.permission_required'; END IF;
  IF p_expected_booking_ids IS NULL OR p_ordered_booking_ids IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.invalid_request'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_needs_attention_order',0));
  PERFORM 1 FROM public.dg_production_bookings b WHERE b.production_date IS NULL AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
    AND b.board_visible IS DISTINCT FROM false FOR UPDATE;
  SELECT COALESCE(pg_catalog.array_agg(b.booking_id ORDER BY b.day_order,b.title ASC NULLS LAST,b.booking_id),ARRAY[]::text[])
  INTO v_current_ids FROM public.dg_production_bookings b WHERE b.production_date IS NULL AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.status='active' AND b.schedule_status='confirmed' AND b.board_visible IS DISTINCT FROM false;
  IF v_current_ids IS DISTINCT FROM p_expected_booking_ids THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.stale_order'; END IF;
  SELECT pg_catalog.count(DISTINCT item) INTO v_distinct_count FROM pg_catalog.unnest(p_ordered_booking_ids) item;
  IF pg_catalog.cardinality(p_ordered_booking_ids)<>pg_catalog.cardinality(v_current_ids) OR v_distinct_count<>pg_catalog.cardinality(v_current_ids)
    OR NOT (p_ordered_booking_ids @> v_current_ids AND v_current_ids @> p_ordered_booking_ids)
  THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.invalid_order'; END IF;
  UPDATE public.dg_production_bookings b SET day_order=requested.ordinality*1024,updated_at=v_now
  FROM pg_catalog.unnest(p_ordered_booking_ids) WITH ORDINALITY requested(booking_id,ordinality) WHERE b.booking_id=requested.booking_id;
  RETURN QUERY SELECT b.booking_id,b.day_order,b.updated_at FROM public.dg_production_bookings b
    WHERE b.production_date IS NULL AND b.booking_id=ANY(p_ordered_booking_ids) ORDER BY b.day_order;
END;
END;
$function$
;
CREATE FUNCTION public.calendar_reschedule_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean)
 RETURNS TABLE(move_id uuid, booking_id text, previous_production_date date, new_production_date date, shop_hours numeric, moved_at timestamp with time zone, action_type text, destination_was_closed boolean, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date;
  v_reason text := NULLIF(pg_catalog.btrim(p_backdate_reason), '');
  v_action_type text;
  v_destination_was_closed boolean;
  v_existing public.dg_production_booking_moves%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_destination_order bigint;
  v_move_id uuid := extensions.gen_random_uuid();
  v_moved_at timestamptz := pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS profile WHERE profile.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active OR v_profile.display_name IS NULL OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) = 0
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS permission WHERE permission.user_id = v_actor AND permission.permission_key = 'calendar' AND permission.access_level = 'use')
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.permission_required'; END IF;
  IF p_command_id IS NULL OR p_booking_id IS NULL OR p_expected_production_date IS NULL OR p_destination_production_date IS NULL OR p_wholly_unstarted_acknowledged IS NULL OR p_closed_date_override_acknowledged IS NULL
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_request'; END IF;
  IF pg_catalog.length(pg_catalog.btrim(p_booking_id)) = 0 OR pg_catalog.length(p_booking_id) > 500 OR p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_booking_id'; END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_command:' || p_command_id::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_booking_moves AS move WHERE move.command_id = p_command_id;
  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor OR v_existing.booking_id IS DISTINCT FROM p_booking_id OR v_existing.from_production_date IS DISTINCT FROM p_expected_production_date OR v_existing.to_production_date IS DISTINCT FROM p_destination_production_date OR v_existing.wholly_unstarted_acknowledged IS DISTINCT FROM p_wholly_unstarted_acknowledged OR v_existing.reason IS DISTINCT FROM v_reason OR v_existing.action_type NOT IN ('reschedule', 'backdate') OR v_existing.closed_date_override_acknowledged IS DISTINCT FROM p_closed_date_override_acknowledged
    THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.command_uuid_collision'; END IF;
    RETURN QUERY SELECT v_existing.move_id, v_existing.booking_id, v_existing.from_production_date, v_existing.to_production_date, v_existing.shop_hours_snapshot, v_existing.moved_at, v_existing.action_type, v_existing.destination_was_closed, 'moved'::text;
    RETURN;
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_booking:' || p_booking_id, 0));
  IF p_expected_production_date <= p_destination_production_date THEN
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_expected_production_date::text, 0));
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_destination_production_date::text, 0));
  ELSE
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_destination_production_date::text, 0));
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_expected_production_date::text, 0));
  END IF;
  SELECT * INTO v_booking FROM public.dg_production_bookings AS booking WHERE booking.booking_id = p_booking_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.not_found'; END IF;
  v_today := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.ineligible_booking'; END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.stale_booking'; END IF;
  IF v_current_date = p_destination_production_date THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.no_change'; END IF;
  v_action_type := CASE WHEN p_destination_production_date < v_today THEN 'backdate' ELSE 'reschedule' END;
  IF v_action_type = 'backdate' THEN
    IF v_reason IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.backdate_reason_required'; END IF;
    IF pg_catalog.length(v_reason) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_backdate_reason'; END IF;
  ELSIF v_reason IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_backdate_reason';
  ELSE v_reason := NULL; END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production' OR v_booking.deleted_at IS NOT NULL OR v_booking.cancelled_at IS NOT NULL OR v_booking.status IS DISTINCT FROM 'active' OR v_booking.schedule_status IS DISTINCT FROM 'confirmed' OR v_booking.board_visible IS NOT DISTINCT FROM false OR v_booking.locked IS NOT DISTINCT FROM true OR v_booking.completed_at IS NOT NULL OR pg_catalog.length(pg_catalog.btrim(v_booking.booking_id)) = 0 OR v_booking.shop_hours IS NULL OR v_booking.shop_hours < 0 OR v_booking.shop_hours > 99999999.99 OR v_booking.shop_hours <> pg_catalog.trunc(v_booking.shop_hours, 2)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.ineligible_booking'; END IF;
  IF v_current_date <= v_today AND p_wholly_unstarted_acknowledged IS DISTINCT FROM true
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.acknowledgement_required'; END IF;
  SELECT EXISTS (SELECT 1 FROM public.dg_daily_capacity AS capacity WHERE capacity.production_date = p_destination_production_date AND capacity.is_closed IS TRUE) INTO v_destination_was_closed;
  IF v_destination_was_closed AND p_closed_date_override_acknowledged IS DISTINCT FROM true THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.closed_date_override_required'; END IF;
  IF NOT v_destination_was_closed AND p_closed_date_override_acknowledged IS DISTINCT FROM false THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_request'; END IF;

  SELECT COALESCE(pg_catalog.max(booking.day_order), 0) + 1024 INTO v_destination_order
  FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_destination_production_date;
  UPDATE public.dg_production_bookings AS booking
  SET production_date = pg_catalog.to_char(p_destination_production_date, 'YYYY-MM-DD'), day_order = v_destination_order, updated_at = v_moved_at
  WHERE booking.booking_id = p_booking_id;
  INSERT INTO public.dg_production_booking_moves (move_id, command_id, booking_id, from_production_date, to_production_date, shop_hours_snapshot, actor_user_id, actor_display_name_snapshot, moved_at, original_updated_at_snapshot, wholly_unstarted_acknowledged, source_system, created_at, action_type, reason, destination_was_closed, closed_date_override_acknowledged)
  VALUES (v_move_id, p_command_id, p_booking_id, v_current_date, p_destination_production_date, v_booking.shop_hours::numeric(10,2), v_actor, pg_catalog.btrim(v_profile.display_name), v_moved_at, v_booking.updated_at, p_wholly_unstarted_acknowledged, 'doorgo_native', v_moved_at, v_action_type, v_reason, v_destination_was_closed, p_closed_date_override_acknowledged);
  RETURN QUERY SELECT v_move_id, p_booking_id, v_current_date, p_destination_production_date, v_booking.shop_hours::numeric(10,2), v_moved_at, v_action_type, v_destination_was_closed, 'moved'::text;
END;
END;
$function$
;
CREATE FUNCTION public.calendar_staff_away_capacity_drag_max(p_staff_id uuid, p_date date)
 RETURNS numeric
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_location text:=public.dg_staff_away_write_location(p_staff_id,NULL);
BEGIN
  IF p_staff_id IS NULL OR p_date IS NULL THEN
    RAISE EXCEPTION USING MESSAGE='staff_away.invalid_request';
  END IF;
  -- Existing periods may reference inactive staff; still enforce company scope.
  IF NOT EXISTS(SELECT 1 FROM public.dg_capacity_staff s WHERE s.staff_id=p_staff_id AND s.company_location=v_location) THEN
    RAISE EXCEPTION USING MESSAGE='staff_away.staff_unavailable';
  END IF;
  IF NOT public.dg_staff_away_is_working_day(v_location,p_date) THEN
    RAISE EXCEPTION USING MESSAGE='staff_away.partial_single_working_date';
  END IF;
  RETURN public.dg_staff_away_full_day_impact(p_staff_id,p_date);
END;$function$
;
CREATE FUNCTION public.complete_fulfillment_orders(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_fulfilled_sales_orders text[], p_remaining_date date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_all text[];v_done text[];v_remaining text[];v_new_item uuid;v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.deleted_at IS NULL AND i.item_type IN('delivery','customer_pickup') FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.item_not_found';END IF;
  IF v_item.revision<>p_expected_revision OR v_item.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='fulfillment.stale_item';END IF;
  SELECT COALESCE(pg_catalog.array_agg(p.sales_order ORDER BY p.sales_order),ARRAY[]::text[]) INTO v_all FROM public.dg_calendar_item_orders m JOIN public.dg_fulfillment_order_portions p ON p.portion_id=m.portion_id WHERE m.item_id=p_item_id AND p.deleted_at IS NULL;
  SELECT COALESCE(pg_catalog.array_agg(DISTINCT x ORDER BY x),ARRAY[]::text[]) INTO v_done FROM pg_catalog.unnest(COALESCE(p_fulfilled_sales_orders,ARRAY[]::text[]))x;
  IF pg_catalog.cardinality(v_done)=0 OR NOT(v_all @> v_done) THEN RAISE EXCEPTION USING MESSAGE='fulfillment.invalid_completion';END IF;
  SELECT COALESCE(pg_catalog.array_agg(x ORDER BY x),ARRAY[]::text[]) INTO v_remaining FROM pg_catalog.unnest(v_all)x WHERE NOT(x=ANY(v_done));
  IF pg_catalog.cardinality(v_remaining)>0 THEN
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:needs_attention',0));v_order:=public.dg_fulfillment_day_order(NULL,NULL);v_new_item:=extensions.gen_random_uuid();
    INSERT INTO public.dg_calendar_items(item_id,item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,timing,fulfillment_note,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)VALUES(v_new_item,v_item.item_type,NULL,NULL,v_item.order_family_key,v_item.customer_name,v_remaining[1],v_item.salesperson,v_item.timing,v_item.fulfillment_note,v_order,v_now,v_now,v_actor,v_actor);
    UPDATE public.dg_calendar_item_orders m SET item_id=v_new_item,send_on_completion=true,attached_at=v_now,attached_by_user_id=v_actor FROM public.dg_fulfillment_order_portions p WHERE m.portion_id=p.portion_id AND m.item_id=p_item_id AND p.sales_order=ANY(v_remaining) AND p.deleted_at IS NULL;
    INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_day_order,actor_user_id,occurred_at,detail)VALUES(extensions.gen_random_uuid(),v_new_item,'split',v_order,v_actor,v_now,pg_catalog.jsonb_build_object('from_item_id',p_item_id,'remaining_orders',v_remaining,'destination','needs_attention'));
  END IF;
  UPDATE public.dg_calendar_items SET completed_at=v_now,completed_by_user_id=v_actor,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail)VALUES(p_command_id,p_item_id,'complete',v_item.scheduled_date,v_item.scheduled_date,v_item.day_order,v_item.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('fulfilled_orders',v_done,'remaining_orders',v_remaining,'split_item_id',v_new_item));
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'completed_at',v_now,'revision',v_item.revision+1,'fulfilled_orders',v_done,'remaining_orders',v_remaining,'split_item_id',v_new_item,'remaining_date',NULL);
END;$function$
;
CREATE FUNCTION public.complete_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date)
 RETURNS TABLE(event_id uuid, booking_id text, production_date date, previous_completed_at timestamp with time zone, resulting_completed_at timestamp with time zone, occurred_at timestamp with time zone, action_type text, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_existing public.dg_production_booking_completion_events%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_event_id uuid := extensions.gen_random_uuid();
  v_occurred_at timestamptz;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND
    OR NOT v_profile.active
    OR v_profile.display_name IS NULL
    OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM public.dg_user_permissions AS permission
      WHERE permission.user_id = v_actor
        AND permission.permission_key = 'production'
        AND permission.access_level = 'use'
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.permission_required';
  END IF;

  IF p_command_id IS NULL
    OR p_booking_id IS NULL
    OR p_expected_production_date IS NULL
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_request';
  END IF;

  IF p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
    OR pg_catalog.length(p_booking_id) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_booking_id';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_completion_command:' || p_command_id::text,
      0
    )
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_move_booking:' || p_booking_id,
      0
    )
  );

  SELECT *
    INTO v_existing
    FROM public.dg_production_booking_completion_events AS completion_event
    WHERE completion_event.command_id = p_command_id;

  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor
      OR v_existing.booking_id IS DISTINCT FROM p_booking_id
      OR v_existing.production_date IS DISTINCT FROM p_expected_production_date
      OR v_existing.action_type IS DISTINCT FROM 'completed'
      OR v_existing.previous_completed_at IS NOT NULL
      OR v_existing.resulting_completed_at IS NULL
      OR v_existing.reopen_reason IS NOT NULL
    THEN
      RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.command_uuid_collision';
    END IF;

    RETURN QUERY
    SELECT
      v_existing.event_id,
      v_existing.booking_id,
      v_existing.production_date,
      v_existing.previous_completed_at,
      v_existing.resulting_completed_at,
      v_existing.occurred_at,
      v_existing.action_type,
      'completed'::text;
    RETURN;
  END IF;

  SELECT *
    INTO v_booking
    FROM public.dg_production_bookings AS booking
    WHERE booking.booking_id = p_booking_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.not_found';
  END IF;

  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.stale_booking';
  END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production'
    OR v_booking.deleted_at IS NOT NULL
    OR v_booking.cancelled_at IS NOT NULL
    OR v_booking.status IS DISTINCT FROM 'active'
    OR v_booking.schedule_status IS DISTINCT FROM 'confirmed'
    OR v_booking.board_visible IS NOT DISTINCT FROM false
    OR v_booking.locked IS NOT DISTINCT FROM true
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_booking.completed_at IS NOT NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.already_completed';
  END IF;

  v_occurred_at := pg_catalog.clock_timestamp();

  UPDATE public.dg_production_bookings AS booking
  SET completed_at = v_occurred_at
  WHERE booking.booking_id = p_booking_id;

  INSERT INTO public.dg_production_booking_completion_events (
    event_id,
    command_id,
    booking_id,
    production_date,
    action_type,
    actor_user_id,
    actor_display_name_snapshot,
    occurred_at,
    previous_completed_at,
    resulting_completed_at,
    reopen_reason,
    created_at
  ) VALUES (
    v_event_id,
    p_command_id,
    p_booking_id,
    v_current_date,
    'completed',
    v_actor,
    pg_catalog.btrim(v_profile.display_name),
    v_occurred_at,
    NULL,
    v_occurred_at,
    NULL,
    v_occurred_at
  );

  RETURN QUERY
  SELECT
    v_event_id,
    p_booking_id,
    v_current_date,
    NULL::timestamptz,
    v_occurred_at,
    v_occurred_at,
    'completed'::text,
    'completed'::text;
END;
END;
$function$
;
CREATE FUNCTION public.convert_calendar_note(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination text, p_scheduled_date date, p_linked_internal_job_id uuid, p_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_staff_id uuid, p_end_date date, p_away_mode text, p_partial_drag_hours numeric, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_note public.dg_calendar_items%ROWTYPE;v_result jsonb;v_now timestamptz:=pg_catalog.clock_timestamp();v_note_command uuid:=extensions.gen_random_uuid();
BEGIN
  IF p_command_id IS NULL OR p_item_id IS NULL OR p_expected_revision IS NULL OR p_destination NOT IN('production','delivery','customer_pickup','staff_away') THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request';END IF;
  IF EXISTS(SELECT 1 FROM public.dg_calendar_item_events WHERE command_id=p_command_id) THEN RETURN pg_catalog.jsonb_build_object('converted',true);END IF;
  SELECT * INTO v_note FROM public.dg_calendar_items WHERE item_id=p_item_id AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND OR v_note.item_type<>'note' THEN RAISE EXCEPTION USING MESSAGE='calendar_item.not_found';END IF;
  IF v_note.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='calendar_item.stale_item';END IF;
  IF v_note.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.completed_item';END IF;
  IF p_destination='staff_away' THEN
    IF p_scheduled_date IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request';END IF;
    v_result:=public.save_staff_away_period(v_note_command,NULL,NULL,p_staff_id,p_scheduled_date,COALESCE(p_end_date,p_scheduled_date),p_away_mode,p_partial_drag_hours,COALESCE(NULLIF(pg_catalog.btrim(p_reason),''),v_note.details,v_note.title));
  ELSIF p_linked_internal_job_id IS NOT NULL AND p_destination IN('delivery','customer_pickup') THEN
    v_result:=public.schedule_linked_fulfillment(v_note_command,p_linked_internal_job_id,p_destination,p_scheduled_date,p_timing,COALESCE(v_note.details,v_note.title));
  ELSE
    v_result:=public.create_calendar_item(v_note_command,p_destination,p_scheduled_date,p_linked_internal_job_id,COALESCE(NULLIF(pg_catalog.btrim(p_name),''),v_note.title),p_sales_order,p_salesperson,p_shop_hours,p_timing,COALESCE(v_note.details,v_note.title),v_note.title,v_note.details);
  END IF;
  UPDATE public.dg_calendar_items SET deleted_at=v_now,deleted_by_user_id=v_actor,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,from_day_order,actor_user_id,occurred_at,detail)
    VALUES(p_command_id,p_item_id,'convert',v_note.scheduled_date,v_note.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('destination',p_destination,'result',v_result));
  RETURN v_result||pg_catalog.jsonb_build_object('converted_from',p_item_id,'destination',p_destination);
END;$function$
;
CREATE FUNCTION public.create_calendar_item(p_command_id uuid, p_item_type text, p_scheduled_date date, p_linked_internal_job_id uuid, p_customer_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_fulfillment_note text, p_title text, p_details text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid; v_job public.dg_native_jobs%ROWTYPE; v_order bigint; v_now timestamptz:=pg_catalog.clock_timestamp();
  v_id uuid:=extensions.gen_random_uuid(); v_booking_id text; v_customer text:=NULLIF(pg_catalog.btrim(p_customer_name),'');
  v_sales_order text:=NULLIF(pg_catalog.btrim(p_sales_order),''); v_salesperson text:=NULLIF(pg_catalog.btrim(p_salesperson),'');
BEGIN
  IF p_command_id IS NULL OR p_item_type NOT IN ('production','delivery','customer_pickup','note')
  THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request'; END IF;
  v_actor:=public.dg_calendar_require_use(false);
  IF p_linked_internal_job_id IS NOT NULL THEN
    IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='jobs' AND (p.access_level='use' OR (p_item_type<>'production' AND p.access_level='view')))
    THEN RAISE EXCEPTION USING MESSAGE='calendar_item.jobs_permission_required'; END IF;
    SELECT * INTO v_job FROM public.dg_native_jobs j WHERE j.internal_job_id=p_linked_internal_job_id AND j.archived_at IS NULL FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.job_not_found'; END IF;
    v_customer:=NULLIF(pg_catalog.btrim(v_job.customer),'');
    v_sales_order:=NULLIF(pg_catalog.btrim(v_job.biztrack_sales_order),'');
    v_salesperson:=NULLIF(pg_catalog.btrim(v_job.salesperson),'');
  END IF;
  IF p_item_type='note' THEN
    v_customer:=COALESCE(NULLIF(pg_catalog.btrim(p_title),''),v_customer);
  ELSIF v_customer IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.name_required'; END IF;
  IF p_item_type='production' AND v_salesperson IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.salesperson_required'; END IF;
  IF p_item_type='production' AND p_linked_internal_job_id IS NOT NULL AND EXISTS(
    SELECT 1 FROM public.dg_production_bookings b
    WHERE b.linked_internal_job_id=p_linked_internal_job_id
      AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL
      AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
      AND b.board_visible IS DISTINCT FROM false
  ) THEN RAISE EXCEPTION USING MESSAGE='calendar_item.production_already_scheduled'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM (
    SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_scheduled_date AND b.deleted_at IS NULL AND b.cancelled_at IS NULL
    UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_scheduled_date AND i.deleted_at IS NULL
  ) x;
  IF p_item_type='production' THEN
    v_booking_id:='manual-'||v_id::text;
    INSERT INTO public.dg_production_bookings(booking_id,job_id,title,production_date,shop_hours,salesperson,status,source,created_at,updated_at,raw_booking,
      schedule_status,booking_kind,board_visible,all_day,calendar_sync_state,locked,created_by,updated_by,source_system,day_order,linked_internal_job_id)
    VALUES(v_booking_id,CASE WHEN p_linked_internal_job_id IS NULL THEN v_sales_order ELSE v_job.visible_identifier END,v_customer,
      CASE WHEN p_scheduled_date IS NULL THEN NULL ELSE p_scheduled_date::text END,CASE WHEN p_linked_internal_job_id IS NULL THEN p_shop_hours ELSE v_job.shop_hours END,v_salesperson,'active','DoorGo Calendar',v_now,v_now,'{}'::jsonb,
      'confirmed','production',true,true,'native',false,v_actor::text,v_actor::text,'doorgo_native',v_order,p_linked_internal_job_id);
    UPDATE public.dg_production_bookings SET day_order=v_order WHERE booking_id=v_booking_id;
    IF p_linked_internal_job_id IS NOT NULL THEN UPDATE public.dg_native_jobs SET shop_date=p_scheduled_date,shop_date_source=CASE WHEN p_scheduled_date IS NULL THEN NULL ELSE 'Manual' END,
      revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE internal_job_id=p_linked_internal_job_id; END IF;
    RETURN pg_catalog.jsonb_build_object('record_kind','production','id',v_booking_id,'scheduled_date',p_scheduled_date,'day_order',v_order);
  END IF;
  INSERT INTO public.dg_calendar_items(item_id,item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,timing,
    fulfillment_note,title,details,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
  VALUES(v_id,p_item_type,p_scheduled_date,p_linked_internal_job_id,COALESCE(v_sales_order,CASE WHEN p_linked_internal_job_id IS NULL THEN NULL ELSE v_job.visible_identifier END),
    v_customer,v_sales_order,v_salesperson,NULLIF(pg_catalog.btrim(p_timing),''),NULLIF(pg_catalog.btrim(p_fulfillment_note),''),
    CASE WHEN p_item_type='note' THEN NULLIF(pg_catalog.btrim(p_title),'') ELSE NULL END,NULLIF(pg_catalog.btrim(p_details),''),v_order,v_now,v_now,v_actor,v_actor);
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at)
  VALUES(p_command_id,v_id,'create',p_scheduled_date,v_order,v_actor,v_now);
  RETURN pg_catalog.jsonb_build_object('record_kind','calendar_item','id',v_id,'scheduled_date',p_scheduled_date,'day_order',v_order);
END;$function$
;
CREATE FUNCTION public.create_production_flow_checkpoint(p_checkpoint_id uuid, p_production_date date, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric DEFAULT NULL::numeric, p_calculation_version text DEFAULT NULL::text, p_note text DEFAULT NULL::text)
 RETURNS dg_production_flow_checkpoints
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_note text := NULLIF(pg_catalog.btrim(p_note), '');
  v_version text := NULLIF(pg_catalog.btrim(p_calculation_version), '');
  v_existing public.dg_production_flow_checkpoints%ROWTYPE;
  v_latest public.dg_production_flow_checkpoints%ROWTYPE;
  v_prior public.dg_production_flow_checkpoints%ROWTYPE;
  v_result public.dg_production_flow_checkpoints%ROWTYPE;
  v_series_count bigint;
  v_row_count bigint;
  v_min_revision integer;
  v_max_revision integer;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS p WHERE p.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS p WHERE p.user_id = v_actor AND p.permission_key = 'production_checkpoints' AND p.access_level = 'use') THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint.permission_required';
  END IF;
  IF p_checkpoint_id IS NULL OR p_production_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_request'; END IF;
  IF p_production_date > v_today THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.future_date_not_allowed'; END IF;
  IF p_opening_carry_hours IS NULL OR p_opening_carry_hours < 0 OR p_opening_carry_hours > 99999999.99
    OR p_calculated_opening_carry_snapshot < 0 OR p_calculated_opening_carry_snapshot > 99999999.99
  THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_carry_value'; END IF;
  IF p_opening_carry_hours <> pg_catalog.trunc(p_opening_carry_hours, 2) OR (p_calculated_opening_carry_snapshot IS NOT NULL AND p_calculated_opening_carry_snapshot <> pg_catalog.trunc(p_calculated_opening_carry_snapshot, 2)) THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint.too_many_decimal_places';
  END IF;
  IF pg_catalog.length(v_note) > 500 OR pg_catalog.length(v_version) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_too_long'; END IF;

  -- Lock every command UUID globally before its date; collisions only serialize unrelated work.
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint_command:' || p_checkpoint_id::text, 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint:' || p_production_date::text, 0));

  SELECT * INTO v_existing FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = p_checkpoint_id;
  IF FOUND THEN
    IF v_existing.recorded_by_user_id IS DISTINCT FROM v_actor
      OR v_existing.production_date IS DISTINCT FROM p_production_date
      OR v_existing.opening_carry_hours IS DISTINCT FROM p_opening_carry_hours
      OR v_existing.calculated_opening_carry_snapshot IS DISTINCT FROM p_calculated_opening_carry_snapshot
      OR v_existing.adjustment_hours_snapshot IS DISTINCT FROM (
        CASE
          WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL
          ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot
        END
      )
      OR v_existing.calculation_version IS DISTINCT FROM v_version
      OR v_existing.note IS DISTINCT FROM v_note
      OR v_existing.confirmed_at IS NULL
    THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    IF v_existing.revision_number > 1 THEN
      SELECT * INTO v_prior FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = v_existing.supersedes_checkpoint_id;
      IF NOT FOUND OR v_prior.confirmed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    END IF;
    RETURN v_existing;
  END IF;

  SELECT count(DISTINCT c.checkpoint_series_id), count(*), min(c.revision_number), max(c.revision_number)
    INTO v_series_count, v_row_count, v_min_revision, v_max_revision
    FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date;
  IF v_row_count = 0 THEN
    INSERT INTO public.dg_production_flow_checkpoints (
      checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status,
      revision_number, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version,
      note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system
    ) VALUES (
      p_checkpoint_id, extensions.gen_random_uuid(), p_production_date, p_opening_carry_hours, 'confirmed', 1,
      p_calculated_opening_carry_snapshot,
      CASE WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot END,
      v_version, v_note, v_actor, 'office_user', pg_catalog.clock_timestamp(), v_actor, 'doorgo_office'
    ) RETURNING * INTO v_result;
    RETURN v_result;
  END IF;
  IF v_series_count <> 1 OR v_min_revision <> 1 OR v_row_count <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  IF EXISTS (SELECT 1 FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date AND c.checkpoint_status = 'confirmed') THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint.already_confirmed';
  END IF;
  SELECT * INTO v_latest FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date ORDER BY c.revision_number DESC LIMIT 1 FOR UPDATE;
  IF v_latest.checkpoint_status <> 'voided' OR v_latest.superseded_by_checkpoint_id IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  UPDATE public.dg_production_flow_checkpoints AS c SET checkpoint_status = 'superseded', superseded_by_checkpoint_id = p_checkpoint_id WHERE c.checkpoint_id = v_latest.checkpoint_id;
  INSERT INTO public.dg_production_flow_checkpoints (
    checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status, revision_number,
    supersedes_checkpoint_id, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version,
    note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system
  ) VALUES (
    p_checkpoint_id, v_latest.checkpoint_series_id, p_production_date, p_opening_carry_hours, 'confirmed', v_latest.revision_number + 1,
    v_latest.checkpoint_id, p_calculated_opening_carry_snapshot,
    CASE WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot END,
    v_version, v_note, v_actor, 'office_user', pg_catalog.clock_timestamp(), v_actor, 'doorgo_office'
  ) RETURNING * INTO v_result;
  RETURN v_result;
END;
END;
$function$
;
CREATE FUNCTION public.delete_calendar_item(p_command_id uuid, p_item_id uuid, p_expected_revision bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_portion public.dg_fulfillment_order_portions%ROWTYPE;v_job_id uuid;v_primary text;v_kind text:='ordinary';v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_item_id IS NULL OR p_expected_revision IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request';END IF;
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.not_found';END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='calendar_item.stale_item';END IF;
  IF v_item.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.completed_item';END IF;
  IF v_item.current_portion_id IS NOT NULL THEN
    SELECT * INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.portion_id=v_item.current_portion_id AND p.deleted_at IS NULL FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.fulfillment_portion_missing';END IF;
    SELECT j.biztrack_sales_order INTO v_primary FROM public.dg_native_jobs j WHERE j.internal_job_id=v_portion.linked_internal_job_id FOR UPDATE;
    IF v_portion.sales_order IS DISTINCT FROM v_primary THEN RAISE EXCEPTION USING MESSAGE='calendar_item.backorder_delete_required';END IF;
    v_job_id:=v_portion.linked_internal_job_id;v_kind:='primary_fulfillment';
  ELSIF v_item.linked_internal_job_id IS NOT NULL AND v_item.item_type IN('delivery','customer_pickup') THEN
    v_job_id:=v_item.linked_internal_job_id;v_kind:='linked_fulfillment';
    PERFORM 1 FROM public.dg_native_jobs j WHERE j.internal_job_id=v_job_id FOR UPDATE;
  END IF;
  UPDATE public.dg_calendar_items SET deleted_at=v_now,deleted_by_user_id=v_actor,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  IF v_job_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=v_job_id AND i.item_type IN('delivery','customer_pickup') AND i.deleted_at IS NULL AND i.completed_at IS NULL) THEN
    UPDATE public.dg_native_jobs SET fulfillment_plan=NULL,delivery_date=NULL,customer_pickup_date=NULL,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE internal_job_id=v_job_id;
  END IF;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,from_day_order,actor_user_id,occurred_at,detail)
  VALUES(p_command_id,p_item_id,'delete',v_item.scheduled_date,v_item.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('source','unified_active_delete','delete_kind',v_kind,'current_portion_id',v_item.current_portion_id,'linked_internal_job_id',v_job_id));
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'delete_kind',v_kind,'deleted_at',v_now,'linked_internal_job_id',v_job_id);
END;$function$
;
CREATE FUNCTION public.delete_calendar_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_updated_at timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_profile public.dg_user_profiles%ROWTYPE;v_booking public.dg_production_bookings%ROWTYPE;v_existing public.dg_production_booking_delete_events%ROWTYPE;v_date date;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_booking_id IS NULL OR p_expected_updated_at IS NULL OR pg_catalog.btrim(p_booking_id)='' OR pg_catalog.length(p_booking_id)>500 OR p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id) THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.invalid_request';END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles p WHERE p.user_id=v_actor;
  IF NOT FOUND OR NOT v_profile.active OR NULLIF(pg_catalog.btrim(v_profile.display_name),'') IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.active_profile_required';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_delete_command:'||p_command_id::text,0));
  SELECT * INTO v_existing FROM public.dg_production_booking_delete_events e WHERE e.command_id=p_command_id;
  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor OR v_existing.booking_id IS DISTINCT FROM p_booking_id OR v_existing.production_date IS DISTINCT FROM p_expected_production_date OR v_existing.original_updated_at_snapshot IS DISTINCT FROM p_expected_updated_at THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.command_uuid_collision';END IF;
    RETURN pg_catalog.jsonb_build_object('booking_id',v_existing.booking_id,'production_date',v_existing.production_date,'deleted_at',v_existing.occurred_at,'status','deleted');
  END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_delete_booking:'||p_booking_id,0));
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.booking_id=p_booking_id FOR UPDATE;
  IF NOT FOUND OR v_booking.deleted_at IS NOT NULL OR v_booking.cancelled_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.not_found';END IF;
  v_date:=public.parse_production_booking_date(v_booking.production_date);
  IF v_booking.booking_kind IS DISTINCT FROM 'production' OR v_booking.status IS DISTINCT FROM 'active' OR v_booking.schedule_status IS DISTINCT FROM 'confirmed' OR v_booking.board_visible IS NOT DISTINCT FROM false THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.ineligible_booking';END IF;
  IF v_booking.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.completed_booking';END IF;
  IF v_date IS DISTINCT FROM p_expected_production_date OR v_booking.updated_at IS DISTINCT FROM p_expected_updated_at THEN RAISE EXCEPTION USING MESSAGE='production_booking_delete.stale_booking';END IF;
  UPDATE public.dg_production_bookings SET deleted_at=v_now,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=p_booking_id;
  IF v_booking.linked_internal_job_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings b WHERE b.linked_internal_job_id=v_booking.linked_internal_job_id AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed' AND b.board_visible IS DISTINCT FROM false) THEN
    UPDATE public.dg_native_jobs SET shop_date=NULL,shop_date_source=NULL,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE internal_job_id=v_booking.linked_internal_job_id AND shop_date IS NOT DISTINCT FROM v_date;
  END IF;
  INSERT INTO public.dg_production_booking_delete_events(command_id,booking_id,actor_user_id,actor_display_name_snapshot,occurred_at,production_date,shop_hours_snapshot,original_updated_at_snapshot,linked_internal_job_id,detail)
  VALUES(p_command_id,p_booking_id,v_actor,pg_catalog.btrim(v_profile.display_name),v_now,v_date,v_booking.shop_hours,v_booking.updated_at,v_booking.linked_internal_job_id,pg_catalog.jsonb_build_object('source','calendar','prior_status',v_booking.status,'prior_schedule_status',v_booking.schedule_status,'prior_day_order',v_booking.day_order));
  RETURN pg_catalog.jsonb_build_object('booking_id',p_booking_id,'production_date',v_date,'deleted_at',v_now,'status','deleted');
END;$function$
;
CREATE FUNCTION public.delete_capacity_closure(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE actor uuid:=auth.uid();location text:=public.dg_settings_scope(true);old public.dg_capacity_closures%ROWTYPE;BEGIN SELECT*INTO old FROM public.dg_capacity_closures WHERE closure_id=p_closure_id AND company_location=location AND deleted_at IS NULL FOR UPDATE;IF NOT FOUND OR old.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.stale_closure';END IF;UPDATE public.dg_capacity_closures SET deleted_at=pg_catalog.clock_timestamp(),deleted_by_user_id=actor,revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=actor WHERE closure_id=p_closure_id;INSERT INTO public.dg_capacity_exception_events VALUES(extensions.gen_random_uuid(),p_command_id,location,'closure',p_closure_id::text,'delete',pg_catalog.to_jsonb(old),NULL,actor,pg_catalog.clock_timestamp());PERFORM public.dg_recalculate_capacity_exception_range(location,old.start_date,old.end_date);END$function$
;
CREATE FUNCTION public.delete_fulfillment_backorder(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_order text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_portion public.dg_fulfillment_order_portions%ROWTYPE;v_primary text;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.current_portion_id IS NOT NULL AND i.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.item_not_found';END IF;
  IF v_item.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='fulfillment.completed_item';END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='fulfillment.stale_item';END IF;
  SELECT * INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.portion_id=v_item.current_portion_id AND p.sales_order=pg_catalog.btrim(p_sales_order) AND p.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.unknown_order';END IF;
  SELECT j.biztrack_sales_order INTO v_primary FROM public.dg_native_jobs j WHERE j.internal_job_id=v_portion.linked_internal_job_id;
  IF v_portion.sales_order=v_primary THEN RAISE EXCEPTION USING MESSAGE='fulfillment.primary_order_required';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_fulfillment_family:'||v_portion.linked_internal_job_id::text||':'||v_portion.family_key,0));
  UPDATE public.dg_fulfillment_order_portions SET deleted_at=v_now,deleted_by_user_id=v_actor WHERE portion_id=v_portion.portion_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,from_day_order,actor_user_id,occurred_at,detail)VALUES(p_command_id,p_item_id,'delete',v_item.scheduled_date,v_item.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('source','delete_backorder_portion','portion_id',v_portion.portion_id,'sales_order',v_portion.sales_order));
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'sales_order',v_portion.sales_order,'item_deleted',true,'remaining_orders',ARRAY[]::text[],'revision',v_item.revision+1);
END;$function$
;
CREATE FUNCTION public.delete_special_day(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE actor uuid:=auth.uid();location text:=public.dg_settings_scope(true);old public.dg_special_days%ROWTYPE;BEGIN SELECT*INTO old FROM public.dg_special_days WHERE special_day_id=p_special_day_id AND company_location=location AND deleted_at IS NULL FOR UPDATE;IF NOT FOUND OR old.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.stale_special_day';END IF;UPDATE public.dg_special_days SET deleted_at=pg_catalog.clock_timestamp(),deleted_by_user_id=actor,revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=actor WHERE special_day_id=p_special_day_id;INSERT INTO public.dg_capacity_exception_events VALUES(extensions.gen_random_uuid(),p_command_id,location,'special_day',p_special_day_id::text,'delete',pg_catalog.to_jsonb(old),NULL,actor,pg_catalog.clock_timestamp());PERFORM public.dg_recalculate_capacity_exception_date(location,old.special_date);END$function$
;
CREATE FUNCTION public.delete_staff_away_period(p_command_id uuid, p_period_id uuid, p_expected_revision bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=auth.uid();v_location text:=public.dg_staff_away_write_location(NULL,p_period_id);v_period public.dg_staff_away_periods%ROWTYPE;v_before jsonb;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_period_id IS NULL THEN RAISE EXCEPTION USING MESSAGE='staff_away.invalid_request';END IF;
  IF EXISTS(SELECT 1 FROM public.dg_staff_away_events e WHERE e.command_id=p_command_id) THEN RETURN pg_catalog.jsonb_build_object('periodId',p_period_id);END IF;
  SELECT * INTO v_period FROM public.dg_staff_away_periods a WHERE a.period_id=p_period_id AND a.company_location=v_location AND a.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='staff_away.not_found';END IF;
  IF v_period.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='staff_away.stale_period';END IF;
  v_before:=pg_catalog.to_jsonb(v_period);
  UPDATE public.dg_staff_away_periods SET deleted_at=v_now,deleted_by_user_id=v_actor,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE period_id=p_period_id RETURNING * INTO v_period;
  INSERT INTO public.dg_staff_away_events(command_id,period_id,action_type,previous_values,new_values,actor_user_id)VALUES(p_command_id,p_period_id,'delete',v_before,pg_catalog.to_jsonb(v_period),v_actor);
  PERFORM public.dg_recalculate_staff_away_capacity(v_location,v_period.start_date,v_period.end_date);
  RETURN pg_catalog.jsonb_build_object('periodId',p_period_id,'startDate',v_period.start_date,'endDate',v_period.end_date);
END $function$
;
CREATE FUNCTION public.dg_admin_list_users()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_users_require_access(false);
  RETURN COALESCE((SELECT pg_catalog.jsonb_agg(public.dg_users_record(p.user_id) ORDER BY p.display_name,p.user_id)
    FROM public.dg_user_profiles p),'[]'::jsonb);
END $function$
;
CREATE FUNCTION public.dg_admin_provision_user(p_user_id uuid, p_display_name text, p_company_location text, p_active boolean, p_permissions jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_users_require_access(true);
  PERFORM public.dg_users_validate_permissions(p_permissions);
  IF p_display_name IS NULL OR length(btrim(p_display_name)) NOT BETWEEN 1 AND 200
    OR length(p_company_location)>200 OR p_active IS NULL THEN RAISE EXCEPTION 'users.invalid_profile'; END IF;
  UPDATE public.dg_administration_guard SET revision = revision + 1 WHERE singleton;
  PERFORM public.dg_users_require_access(true);
  INSERT INTO public.dg_user_profiles(user_id,display_name,company_location,active,is_manager,must_change_password)
  VALUES(p_user_id,btrim(p_display_name),NULLIF(btrim(p_company_location),''),p_active,false,true);
  INSERT INTO public.dg_permission_assignments(user_id,grants) VALUES (p_user_id,p_permissions);
  PERFORM public.dg_refresh_effective_module_grants(p_user_id,p_permissions);
  RETURN public.dg_users_record(p_user_id);
END $function$
;
CREATE FUNCTION public.dg_admin_require_password_change(p_user_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_users_require_access(true);
  UPDATE public.dg_user_profiles SET must_change_password=true,updated_at=pg_catalog.now() WHERE user_id=p_user_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'users.not_found'; END IF;
  RETURN public.dg_users_record(p_user_id);
END $function$
;
CREATE FUNCTION public.dg_admin_set_user_active(p_user_id uuid, p_active boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE actor uuid := public.dg_users_require_access(true);
BEGIN
  IF p_active IS NULL THEN RAISE EXCEPTION 'users.invalid_active'; END IF;
  IF actor=p_user_id AND NOT p_active THEN RAISE EXCEPTION 'users.self_deactivation'; END IF;
  UPDATE public.dg_user_profiles SET active=p_active,updated_at=pg_catalog.now() WHERE user_id=p_user_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'users.not_found'; END IF;
  RETURN public.dg_users_record(p_user_id);
END $function$
;
CREATE FUNCTION public.dg_admin_update_permissions(p_user_id uuid, p_permissions jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_users_require_access(true);
  PERFORM public.dg_users_validate_permissions(p_permissions);
  IF p_permissions->>'administration' <> 'use' THEN
    PERFORM public.dg_guard_last_administrator(p_user_id);
  ELSE
    UPDATE public.dg_administration_guard SET revision = revision + 1 WHERE singleton;
  END IF;
  PERFORM public.dg_users_require_access(true);
  PERFORM 1 FROM public.dg_user_profiles p WHERE p.user_id=p_user_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'users.not_found'; END IF;
  INSERT INTO public.dg_permission_assignments(user_id,grants) VALUES (p_user_id,p_permissions)
  ON CONFLICT (user_id) DO UPDATE SET grants = dg_permission_assignments.grants || EXCLUDED.grants;
  PERFORM public.dg_refresh_effective_module_grants(p_user_id,p_permissions);
  RETURN public.dg_users_record(p_user_id);
END $function$
;
CREATE FUNCTION public.dg_apply_staff_away_to_capacity_row()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE location text;away numeric;special numeric;override_value numeric;closed boolean;
  base_available numeric:=CASE WHEN NEW.capacity_source='closure'AND NULLIF(NEW.details->>'calculated_available_hours','')IS NOT NULL THEN(NEW.details->>'calculated_available_hours')::numeric ELSE NEW.available_hours END;
  base_deduction numeric:=COALESCE(NEW.deduction_hours,0);
BEGIN
 IF pg_catalog.current_setting('doorgo.capacity_exception_recalc',true)='1'OR pg_catalog.current_setting('doorgo.staff_away_recalc',true)='1'THEN RETURN NEW;END IF;
 SELECT COALESCE(NULLIF(pg_catalog.btrim(p.company_location),''),'default')INTO location FROM public.dg_user_profiles p WHERE p.active ORDER BY p.created_at LIMIT 1;
 IF location IS NULL THEN RETURN NEW;END IF;
 away:=public.dg_staff_away_deduction(location,NEW.production_date);special:=public.dg_special_day_capacity(location,NEW.production_date);override_value:=public.dg_capacity_override_value(location,NEW.production_date);closed:=public.dg_capacity_exception_is_closed(location,NEW.production_date);
 NEW.available_hours:=CASE WHEN override_value IS NOT NULL THEN override_value WHEN closed THEN 0 WHEN special IS NOT NULL THEN special WHEN base_available IS NULL THEN NULL ELSE GREATEST(0::numeric,base_available-away)END;
 NEW.staff_capacity_hours:=CASE WHEN special IS NOT NULL THEN special ELSE NEW.staff_capacity_hours END;NEW.deduction_hours:=CASE WHEN special IS NOT NULL THEN base_deduction ELSE base_deduction+away END;NEW.capacity_source:=CASE WHEN override_value IS NOT NULL THEN'override'WHEN closed THEN'closure'WHEN base_available IS NULL AND special IS NULL THEN'unknown'ELSE'calculated'END;NEW.is_closed:=closed AND override_value IS NULL;
 NEW.details:=COALESCE(NEW.details,'{}'::jsonb)||pg_catalog.jsonb_build_object('native_capacity_layers_applied',true,'native_capacity_bridge_available_hours',base_available,'native_capacity_bridge_deduction_hours',base_deduction,'native_staff_away_deduction_hours',away,'native_special_day_capacity',special,'native_capacity_closed',closed,'native_capacity_override',override_value);RETURN NEW;
END$function$
;
CREATE FUNCTION public.dg_archive_native_job(p_internal_job_id uuid, p_expected_revision bigint, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid(); v_job public.dg_native_jobs%ROWTYPE; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles AS profile WHERE profile.user_id=v_actor AND profile.active=true FOR UPDATE)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS permission WHERE permission.user_id=v_actor
    AND permission.permission_key='jobs' AND permission.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='native_job.permission_required'; END IF;
  SELECT * INTO v_job FROM public.dg_native_jobs AS job WHERE job.internal_job_id=p_internal_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='native_job.not_found'; END IF;
  IF v_job.archived_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.archived'; END IF;
  IF v_job.revision IS DISTINCT FROM p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='native_job.stale_revision'; END IF;
  UPDATE public.dg_native_jobs AS job SET archived_at=v_now,archived_by_user_id=v_actor,
    archive_reason=NULLIF(pg_catalog.btrim(p_reason),''),revision=job.revision+1,updated_at=v_now,updated_by_user_id=v_actor
  WHERE job.internal_job_id=p_internal_job_id;
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),
    'lines',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
      FROM public.dg_native_job_lines AS line WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb))
    FROM public.dg_native_jobs AS job WHERE job.internal_job_id=p_internal_job_id);
END;
END;
$function$
;
CREATE FUNCTION public.dg_business_eligible()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT EXISTS (
    SELECT 1 FROM public.dg_user_profiles p
    WHERE p.user_id = auth.uid() AND p.active AND p.must_change_password IS FALSE
  );
$function$
;
CREATE FUNCTION public.dg_calendar_exception_scope()
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();
DECLARE v_actor uuid:=auth.uid();v_location text;BEGIN IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.authentication_required';END IF;SELECT COALESCE(NULLIF(pg_catalog.btrim(p.company_location),''),'default')INTO v_location FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active;IF v_location IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='calendar'AND p.access_level IN('view','use'))THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.permission_required';END IF;RETURN v_location;END;
END;
$function$
;
CREATE FUNCTION public.dg_calendar_require_use(p_require_production boolean DEFAULT false)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true)
  THEN RAISE EXCEPTION USING MESSAGE='calendar_item.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='calendar_item.permission_required'; END IF;
  IF p_require_production AND NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='production' AND p.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='calendar_item.production_permission_required'; END IF;
  RETURN v_actor;
END;
END;
$function$
;
CREATE FUNCTION public.dg_capacity_exception_is_closed(p_location text, p_date date)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$SELECT EXISTS(SELECT 1 FROM public.dg_capacity_closures c WHERE c.company_location=p_location AND c.deleted_at IS NULL AND p_date BETWEEN c.start_date AND c.end_date)OR EXISTS(SELECT 1 FROM public.dg_company_calendar_settings s CROSS JOIN LATERAL public.dg_regional_holiday_candidates(s.region_code,EXTRACT(YEAR FROM p_date)::integer)h WHERE s.company_location=p_location AND h.holiday_date=p_date AND COALESCE((SELECT x.enabled FROM public.dg_regional_holiday_settings x WHERE x.company_location=p_location AND x.holiday_year=EXTRACT(YEAR FROM p_date)::integer AND x.holiday_key=h.holiday_key),true))$function$
;
CREATE FUNCTION public.dg_capacity_override_value(p_location text, p_date date)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$SELECT o.override_capacity FROM public.dg_capacity_overrides o WHERE o.company_location=p_location AND o.override_date=p_date$function$
;
CREATE FUNCTION public.dg_create_native_job(p_command_id uuid, p_origin text, p_legacy_job_id text, p_legacy_identifier_kind text, p_header jsonb, p_lines jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_origin text := NULLIF(pg_catalog.btrim(p_origin), '');
  v_legacy_job_id text := NULLIF(pg_catalog.btrim(p_legacy_job_id), '');
  v_legacy_kind text := NULLIF(pg_catalog.btrim(p_legacy_identifier_kind), '');
  v_sales_order text;
  v_dg_reference text;
  v_visible_identifier text;
  v_visible_kind text;
  v_job_id uuid := extensions.gen_random_uuid();
  v_fingerprint text;
  v_receipt public.dg_native_job_create_commands%ROWTYPE;
  v_candidate bigint;
  v_now timestamptz := pg_catalog.clock_timestamp();
  v_line jsonb;
  v_line_id uuid;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.authentication_required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor AND profile.active = true
    FOR UPDATE
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.active_profile_required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'jobs'
      AND permission.access_level = 'use'
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.permission_required';
  END IF;
  IF p_command_id IS NULL OR pg_catalog.jsonb_typeof(p_header) <> 'object'
    OR pg_catalog.jsonb_typeof(p_lines) <> 'array' OR pg_catalog.jsonb_array_length(p_lines) = 0
  THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line) <> 'object')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_object_keys(p_header) AS key
    WHERE key <> ALL(ARRAY[
      'biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson',
      'notes','hinge_color','shop_hours','shop_hours_source','po_numbers','fulfillment_plan',
      'delivery_date','customer_pickup_date','shop_date','shop_date_source'
    ]::text[])
  ) OR EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    CROSS JOIN LATERAL pg_catalog.jsonb_object_keys(line) AS key
    WHERE key <> ALL(ARRAY[
      'line_id','line_index','line_status','mode','door_type','config','width','height','custom_slab',
      'custom_slab_width','custom_slab_height','hand','prep','glass','jamb_width','jamb_type','sill',
      'weatherstrip','hinge_type','notes','qty','ro_width','ro_height','material','door_thickness',
      'rip_jamb','glass_calc_status','glass_workorder_detail','vendor_copy_text','glass_warnings',
      'glass_blockers','glass_override','glass_units','glass_calc','sidelight_type','sidelight_glass',
      'transom_glass','sidelight_measurement_left','sidelight_measurement_right','panel_sidelight_width',
      'panel_sidelights','sidelight_specifications','transom_t_bar_size','transom_glass_type_code','transom_custom_glass_description','include_diagram_on_work_order'
    ]::text[])
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
  END IF;

  v_sales_order := NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'), '');
  v_fingerprint := pg_catalog.encode(extensions.digest(pg_catalog.convert_to(
    pg_catalog.jsonb_build_object('origin', v_origin, 'legacy_job_id', v_legacy_job_id,
      'legacy_identifier_kind', v_legacy_kind, 'header', p_header, 'lines', p_lines)::text,
    'UTF8'), 'sha256'), 'hex');

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('dg_native_job_create_command:' || p_command_id::text, 0)
  );
  SELECT * INTO v_receipt FROM public.dg_native_job_create_commands AS command
  WHERE command.command_id = p_command_id;
  IF FOUND THEN
    IF v_receipt.actor_user_id IS DISTINCT FROM v_actor
      OR v_receipt.request_fingerprint IS DISTINCT FROM v_fingerprint
    THEN
      RAISE EXCEPTION USING MESSAGE = 'native_job.idempotency_conflict';
    END IF;
    RETURN (
      SELECT pg_catalog.jsonb_build_object('job', pg_catalog.to_jsonb(job),
        'lines', COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
          FROM public.dg_native_job_lines AS line WHERE line.internal_job_id = job.internal_job_id), '[]'::jsonb),
        'idempotent_replay', true)
      FROM public.dg_native_jobs AS job WHERE job.internal_job_id = v_receipt.internal_job_id
    );
  END IF;

  IF v_origin = 'native' THEN
    IF v_legacy_job_id IS NOT NULL OR v_legacy_kind IS NOT NULL THEN
      RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
    END IF;
    LOOP
      v_candidate := pg_catalog.nextval('public.dg_native_job_reference_seq'::pg_catalog.regclass);
      IF v_candidate > 999999 THEN RAISE EXCEPTION USING MESSAGE = 'native_job.unavailable'; END IF;
      v_dg_reference := 'DG-' || pg_catalog.lpad(v_candidate::text, 6, '0');
      EXIT WHEN NOT EXISTS (
        SELECT 1 FROM public.dg_native_jobs AS job
        WHERE pg_catalog.lower(pg_catalog.btrim(job.door_go_reference)) = pg_catalog.lower(v_dg_reference)
      ) AND NOT EXISTS (
        SELECT 1 FROM public.dg_jobs AS legacy
        WHERE pg_catalog.lower(pg_catalog.btrim(legacy.job_id)) = pg_catalog.lower(v_dg_reference)
      );
    END LOOP;
    IF v_sales_order IS NULL THEN
      v_visible_identifier := v_dg_reference; v_visible_kind := 'door_go_reference';
    ELSE
      v_visible_identifier := v_sales_order; v_visible_kind := 'biztrack_sales_order';
    END IF;
  ELSIF v_origin = 'legacy_transfer' THEN
    IF v_legacy_job_id IS NULL OR v_legacy_kind NOT IN ('biztrack_sales_order', 'door_go_reference') THEN
      RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
    END IF;
    v_visible_identifier := v_legacy_job_id; v_visible_kind := v_legacy_kind;
    IF v_legacy_kind = 'biztrack_sales_order' THEN
      IF v_sales_order IS NOT NULL AND pg_catalog.lower(v_sales_order) <> pg_catalog.lower(v_legacy_job_id) THEN
        RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
      END IF;
      v_sales_order := v_legacy_job_id; v_dg_reference := NULL;
    ELSE
      v_dg_reference := v_legacy_job_id;
    END IF;
  ELSE
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
  END IF;

  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS job WHERE v_sales_order IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(job.biztrack_sales_order)) = pg_catalog.lower(v_sales_order))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_sales_order'; END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS job WHERE v_dg_reference IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(job.door_go_reference)) = pg_catalog.lower(v_dg_reference))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_door_go_reference'; END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS job WHERE v_legacy_job_id IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(job.legacy_job_id)) = pg_catalog.lower(v_legacy_job_id))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_legacy_transfer'; END IF;

  IF pg_catalog.jsonb_typeof(COALESCE(p_header->'po_numbers', '[]'::jsonb)) <> 'array'
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value)
      WHERE po.value !~ '^[0-9]+$')
    OR (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)))
      <> (SELECT pg_catalog.count(DISTINCT value) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line) <> 'object'
      OR (line ? 'line_id' AND COALESCE(line->>'line_id','') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_warnings','[]'::jsonb)) <> 'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_blockers','[]'::jsonb)) <> 'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_units','[]'::jsonb)) <> 'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'panel_sidelights','[]'::jsonb)) <> 'array'
      OR (line ? 'glass_override' AND line->'glass_override' <> 'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_override') <> 'object')
      OR (line ? 'glass_calc' AND line->'glass_calc' <> 'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_calc') <> 'object')
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_warnings','[]'::jsonb)) AS warning
        WHERE pg_catalog.jsonb_typeof(warning)<>'object' OR NULLIF(warning->>'code','') IS NULL OR NULLIF(warning->>'message','') IS NULL)
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_blockers','[]'::jsonb)) AS blocker
        WHERE pg_catalog.jsonb_typeof(blocker)<>'object' OR NULLIF(blocker->>'code','') IS NULL OR NULLIF(blocker->>'message','') IS NULL))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE NOT public.dg_validate_direct_dimension_glass_source(line)
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
    <> (SELECT pg_catalog.count(DISTINCT line->>'line_id') FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  INSERT INTO public.dg_native_jobs (
    internal_job_id,biztrack_sales_order,door_go_reference,visible_identifier,visible_identifier_kind,
    origin,legacy_job_id,legacy_identifier_kind,lifecycle_stage,customer,site_address,phone,email,
    salesperson,notes,hinge_color,shop_hours,shop_hours_source,po_numbers,fulfillment_plan,
    delivery_date,customer_pickup_date,shop_date,shop_date_source,created_at,updated_at,
    created_by_user_id,updated_by_user_id
  ) VALUES (
    v_job_id,v_sales_order,v_dg_reference,v_visible_identifier,v_visible_kind,v_origin,v_legacy_job_id,v_legacy_kind,
    COALESCE(p_header->>'lifecycle_stage','Draft'),NULLIF(pg_catalog.btrim(p_header->>'customer'),''),
    NULLIF(pg_catalog.btrim(p_header->>'site_address'),''),NULLIF(pg_catalog.btrim(p_header->>'phone'),''),
    NULLIF(pg_catalog.btrim(p_header->>'email'),''),NULLIF(pg_catalog.btrim(p_header->>'salesperson'),''),
    NULLIF(p_header->>'notes',''),NULLIF(pg_catalog.btrim(p_header->>'hinge_color'),''),
    NULLIF(p_header->>'shop_hours','')::numeric,NULLIF(p_header->>'shop_hours_source',''),
    COALESCE(p_header->'po_numbers','[]'::jsonb),NULLIF(p_header->>'fulfillment_plan',''),
    NULLIF(p_header->>'delivery_date','')::date,NULLIF(p_header->>'customer_pickup_date','')::date,
    NULLIF(p_header->>'shop_date','')::date,NULLIF(p_header->>'shop_date_source',''),v_now,v_now,v_actor,v_actor
  );

  FOR v_line IN SELECT value FROM pg_catalog.jsonb_array_elements(p_lines) LOOP
    v_line_id := COALESCE(NULLIF(v_line->>'line_id','')::uuid, extensions.gen_random_uuid());
    INSERT INTO public.dg_native_job_lines (
      line_id,internal_job_id,line_index,line_status,mode,door_type,config,width,height,custom_slab,
      custom_slab_width,custom_slab_height,hand,prep,glass,jamb_width,jamb_type,sill,weatherstrip,
      hinge_type,notes,qty,ro_width,ro_height,material,door_thickness,rip_jamb,glass_calc_status,
      glass_workorder_detail,vendor_copy_text,glass_warnings,glass_blockers,glass_override,glass_units,
      glass_calc,sidelight_type,sidelight_glass,transom_glass,sidelight_measurement_left,
      sidelight_measurement_right,panel_sidelight_width,panel_sidelights,sidelight_specifications,
      transom_t_bar_size,transom_glass_type_code,transom_custom_glass_description,include_diagram_on_work_order,
      created_at,updated_at,created_by_user_id,updated_by_user_id
    ) VALUES (
      v_line_id,v_job_id,(v_line->>'line_index')::integer,COALESCE(v_line->>'line_status','Active'),v_line->>'mode',
      NULLIF(v_line->>'door_type',''),v_line->>'config',v_line->>'width',v_line->>'height',NULLIF(v_line->>'custom_slab',''),
      NULLIF(v_line->>'custom_slab_width',''),NULLIF(v_line->>'custom_slab_height',''),NULLIF(v_line->>'hand',''),
      NULLIF(v_line->>'prep',''),NULLIF(v_line->>'glass',''),NULLIF(v_line->>'jamb_width',''),NULLIF(v_line->>'jamb_type',''),
      NULLIF(v_line->>'sill',''),NULLIF(v_line->>'weatherstrip',''),NULLIF(v_line->>'hinge_type',''),NULLIF(v_line->>'notes',''),
      COALESCE((v_line->>'qty')::integer,1),NULLIF(v_line->>'ro_width',''),NULLIF(v_line->>'ro_height',''),
      NULLIF(v_line->>'material',''),NULLIF(v_line->>'door_thickness',''),NULLIF(v_line->>'rip_jamb',''),
      NULLIF(v_line->>'glass_calc_status',''),NULLIF(v_line->>'glass_workorder_detail',''),NULLIF(v_line->>'vendor_copy_text',''),
      COALESCE(v_line->'glass_warnings','[]'::jsonb),COALESCE(v_line->'glass_blockers','[]'::jsonb),
      NULLIF(v_line->'glass_override','null'::jsonb),COALESCE(v_line->'glass_units','[]'::jsonb),NULLIF(v_line->'glass_calc','null'::jsonb),
      NULLIF(v_line->>'sidelight_type',''),NULLIF(v_line->>'sidelight_glass',''),NULLIF(v_line->>'transom_glass',''),
      NULLIF(v_line->>'sidelight_measurement_left',''),NULLIF(v_line->>'sidelight_measurement_right',''),
      NULLIF(v_line->>'panel_sidelight_width',''),COALESCE(v_line->'panel_sidelights','[]'::jsonb),
      COALESCE(NULLIF(v_line->'sidelight_specifications','null'::jsonb),'[]'::jsonb),
      NULLIF(v_line->>'transom_t_bar_size',''),NULLIF(v_line->>'transom_glass_type_code',''),
      NULLIF(v_line->>'transom_custom_glass_description',''),
      COALESCE((v_line->>'include_diagram_on_work_order')::boolean,true),v_now,v_now,v_actor,v_actor
    );
  END LOOP;
  INSERT INTO public.dg_native_job_create_commands(command_id,actor_user_id,request_fingerprint,internal_job_id,created_at)
    VALUES(p_command_id,v_actor,v_fingerprint,v_job_id,v_now);
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),
    'lines',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
      FROM public.dg_native_job_lines AS line WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb),
    'idempotent_replay',false) FROM public.dg_native_jobs AS job WHERE job.internal_job_id=v_job_id);
EXCEPTION
  WHEN unique_violation THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_identifier';
  WHEN check_violation OR not_null_violation OR invalid_text_representation THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
END;
END;
$function$
;
CREATE FUNCTION public.dg_create_transferred_native_job(p_command_id uuid, p_provenance jsonb, p_header jsonb, p_lines jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid:=auth.uid(); v_job_id uuid:=extensions.gen_random_uuid(); v_now timestamptz:=pg_catalog.clock_timestamp();
  v_kind text; v_value text; v_sales text; v_dg text; v_legacy text; v_visible text; v_visible_kind text;
  v_source_fingerprint text; v_request_fingerprint text; v_receipt public.dg_native_job_create_commands%ROWTYPE;
  v_line jsonb; v_line_id uuid; v_constraint text;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles profile WHERE profile.user_id=v_actor AND profile.active=true FOR UPDATE)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions permission WHERE permission.user_id=v_actor
    AND permission.permission_key='jobs' AND permission.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='native_job.permission_required'; END IF;
  IF p_command_id IS NULL OR pg_catalog.jsonb_typeof(p_provenance)<>'object'
    OR pg_catalog.jsonb_typeof(p_header)<>'object' OR pg_catalog.jsonb_typeof(p_lines)<>'array'
    OR pg_catalog.jsonb_array_length(p_lines)=0
  THEN RAISE EXCEPTION USING MESSAGE='native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(p_provenance) key WHERE key<>ALL(ARRAY[
      'direction','source_system','source_job_state','transfer_schema','transfer_version','source_identifier_kind',
      'source_identifier_value','source_saved_at','exported_at','source_fingerprint']::text[]))
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(p_header) key WHERE key<>ALL(ARRAY[
      'biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson','notes','hinge_color',
      'shop_hours','shop_hours_source','po_numbers','fulfillment_plan','delivery_date','customer_pickup_date','shop_date','shop_date_source']::text[]))
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) line CROSS JOIN LATERAL pg_catalog.jsonb_object_keys(line) key
      WHERE key<>ALL(ARRAY['line_id','line_index','line_status','mode','door_type','config','width','height','custom_slab',
      'custom_slab_width','custom_slab_height','hand','prep','glass','jamb_width','jamb_type','sill','weatherstrip','hinge_type',
      'notes','qty','ro_width','ro_height','material','door_thickness','rip_jamb','glass_calc_status','glass_workorder_detail',
      'vendor_copy_text','glass_warnings','glass_blockers','glass_override','glass_units','glass_calc','sidelight_type',
      'sidelight_glass','transom_glass','sidelight_measurement_left','sidelight_measurement_right','panel_sidelight_width',
      'panel_sidelights','sidelight_specifications','transom_t_bar_size','transom_glass_type_code','transom_custom_glass_description','include_diagram_on_work_order']::text[]))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.unsupported_payload'; END IF;


  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE NOT public.dg_validate_direct_dimension_glass_source(line)
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  v_kind:=p_provenance->>'source_identifier_kind'; v_value:=NULLIF(pg_catalog.btrim(p_provenance->>'source_identifier_value'),'');
  v_source_fingerprint:=p_provenance->>'source_fingerprint'; v_sales:=NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'),'');
  IF p_provenance->>'direction'<>'legacy_to_native' OR p_provenance->>'source_system'<>'legacy-doorgo'
    OR p_provenance->>'source_job_state'<>'active' OR p_provenance->>'transfer_schema'<>'doorgo.legacy-job-transfer'
    OR p_provenance->>'transfer_version'<>'1' OR v_kind NOT IN ('biztrack_sales_order','door_go_reference','legacy_job_id')
    OR v_value IS NULL OR v_source_fingerprint !~ '^[0-9a-f]{64}$'
    OR NULLIF(p_provenance->>'source_saved_at','')::timestamptz IS NULL
    OR NULLIF(p_provenance->>'exported_at','')::timestamptz IS NULL
  THEN RAISE EXCEPTION USING MESSAGE='native_job.invalid_transfer_provenance'; END IF;
  IF (v_kind='door_go_reference' AND v_value!~'^DG-[0-9]{6}$')
    OR (v_kind='legacy_job_id' AND v_value!~'^JOB-[0-9]{4,}$')
    OR (v_kind='biztrack_sales_order' AND v_value~'^(DG-|JOB-)')
  THEN RAISE EXCEPTION USING MESSAGE='native_job.invalid_identifier_kind'; END IF;
  IF v_kind='biztrack_sales_order' AND v_sales IS NOT NULL
    AND pg_catalog.lower(v_sales)<>pg_catalog.lower(v_value)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.identifier_mismatch'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) WITH ORDINALITY item(line,ordinal)
    WHERE COALESCE(line->>'line_status','')<>'Active' OR (line->>'line_id') IS NULL
      OR (line->>'line_id')::uuid IS NULL OR (line->>'line_index')::integer<>ordinal)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.validation_failed'; END IF;

  IF v_kind='biztrack_sales_order' THEN v_sales:=v_value;
  ELSIF v_kind='door_go_reference' THEN v_dg:=v_value;
  ELSE v_legacy:=v_value; END IF;
  IF v_sales IS NOT NULL THEN v_visible:=v_sales; v_visible_kind:='biztrack_sales_order';
  ELSIF v_dg IS NOT NULL THEN v_visible:=v_dg; v_visible_kind:='door_go_reference';
  ELSE v_visible:=v_legacy; v_visible_kind:='legacy_job_id'; END IF;

  v_request_fingerprint:=pg_catalog.encode(extensions.digest(pg_catalog.convert_to(
    pg_catalog.jsonb_build_object('provenance',p_provenance,'header',p_header,'lines',p_lines)::text,'UTF8'),'sha256'),'hex');
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_native_job_create_command:'||p_command_id::text,0));
  SELECT * INTO v_receipt FROM public.dg_native_job_create_commands command WHERE command.command_id=p_command_id;
  IF FOUND THEN
    IF v_receipt.actor_user_id IS DISTINCT FROM v_actor OR v_receipt.request_fingerprint IS DISTINCT FROM v_request_fingerprint
    THEN RAISE EXCEPTION USING MESSAGE='native_job.idempotency_conflict'; END IF;
    RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),'lines',COALESCE((SELECT
      pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index) FROM public.dg_native_job_lines line
      WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb),'idempotent_replay',true)
      FROM public.dg_native_jobs job WHERE job.internal_job_id=v_receipt.internal_job_id);
  END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs job WHERE job.transfer_source_fingerprint=v_source_fingerprint)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_source_fingerprint'; END IF;
  IF v_sales IS NOT NULL AND EXISTS (SELECT 1 FROM public.dg_native_jobs job WHERE pg_catalog.lower(job.biztrack_sales_order)=pg_catalog.lower(v_sales))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_sales_order'; END IF;
  IF v_dg IS NOT NULL AND EXISTS (SELECT 1 FROM public.dg_native_jobs job
    WHERE pg_catalog.lower(job.door_go_reference)=pg_catalog.lower(v_dg))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_door_go_reference'; END IF;
  IF v_legacy IS NOT NULL AND EXISTS (SELECT 1 FROM public.dg_native_jobs job WHERE pg_catalog.lower(job.legacy_job_id)=pg_catalog.lower(v_legacy))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_legacy_job_id'; END IF;

  INSERT INTO public.dg_native_jobs(internal_job_id,biztrack_sales_order,door_go_reference,visible_identifier,
    visible_identifier_kind,origin,legacy_job_id,legacy_identifier_kind,transfer_source_system,transfer_schema,
    transfer_version,transfer_source_identifier_kind,transfer_source_identifier_value,transfer_source_saved_at,
    transfer_exported_at,transfer_source_fingerprint,lifecycle_stage,customer,site_address,phone,email,salesperson,notes,
    hinge_color,shop_hours,shop_hours_source,po_numbers,fulfillment_plan,delivery_date,customer_pickup_date,shop_date,
    shop_date_source,created_at,updated_at,created_by_user_id,updated_by_user_id)
  VALUES(v_job_id,v_sales,v_dg,v_visible,v_visible_kind,'legacy_transfer',v_legacy,v_kind,'legacy-doorgo',
    'doorgo.legacy-job-transfer',1,v_kind,v_value,(p_provenance->>'source_saved_at')::timestamptz,
    (p_provenance->>'exported_at')::timestamptz,v_source_fingerprint,COALESCE(p_header->>'lifecycle_stage','Draft'),
    NULLIF(pg_catalog.btrim(p_header->>'customer'),''),NULLIF(pg_catalog.btrim(p_header->>'site_address'),''),
    NULLIF(pg_catalog.btrim(p_header->>'phone'),''),NULLIF(pg_catalog.btrim(p_header->>'email'),''),
    NULLIF(pg_catalog.btrim(p_header->>'salesperson'),''),NULLIF(p_header->>'notes',''),
    NULLIF(pg_catalog.btrim(p_header->>'hinge_color'),''),NULLIF(p_header->>'shop_hours','')::numeric,
    NULLIF(p_header->>'shop_hours_source',''),COALESCE(p_header->'po_numbers','[]'::jsonb),
    NULLIF(p_header->>'fulfillment_plan',''),NULLIF(p_header->>'delivery_date','')::date,
    NULLIF(p_header->>'customer_pickup_date','')::date,NULLIF(p_header->>'shop_date','')::date,
    NULLIF(p_header->>'shop_date_source',''),v_now,v_now,v_actor,v_actor);

  FOR v_line IN SELECT value FROM pg_catalog.jsonb_array_elements(p_lines) LOOP
    v_line_id:=(v_line->>'line_id')::uuid;
    INSERT INTO public.dg_native_job_lines(line_id,internal_job_id,line_index,line_status,mode,door_type,config,width,height,
      custom_slab,custom_slab_width,custom_slab_height,hand,prep,glass,jamb_width,jamb_type,sill,weatherstrip,hinge_type,
      notes,qty,ro_width,ro_height,material,door_thickness,rip_jamb,glass_calc_status,glass_workorder_detail,vendor_copy_text,
      glass_warnings,glass_blockers,glass_override,glass_units,glass_calc,sidelight_type,sidelight_glass,transom_glass,
      sidelight_measurement_left,sidelight_measurement_right,panel_sidelight_width,panel_sidelights,
      sidelight_specifications,transom_t_bar_size,transom_glass_type_code,transom_custom_glass_description,
      include_diagram_on_work_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
    VALUES(v_line_id,v_job_id,(v_line->>'line_index')::integer,'Active',v_line->>'mode',NULLIF(v_line->>'door_type',''),
      v_line->>'config',v_line->>'width',v_line->>'height',NULLIF(v_line->>'custom_slab',''),
      NULLIF(v_line->>'custom_slab_width',''),NULLIF(v_line->>'custom_slab_height',''),NULLIF(v_line->>'hand',''),
      NULLIF(v_line->>'prep',''),NULLIF(v_line->>'glass',''),NULLIF(v_line->>'jamb_width',''),NULLIF(v_line->>'jamb_type',''),
      NULLIF(v_line->>'sill',''),NULLIF(v_line->>'weatherstrip',''),NULLIF(v_line->>'hinge_type',''),NULLIF(v_line->>'notes',''),
      COALESCE((v_line->>'qty')::integer,1),NULLIF(v_line->>'ro_width',''),NULLIF(v_line->>'ro_height',''),
      NULLIF(v_line->>'material',''),NULLIF(v_line->>'door_thickness',''),NULLIF(v_line->>'rip_jamb',''),
      NULLIF(v_line->>'glass_calc_status',''),NULLIF(v_line->>'glass_workorder_detail',''),NULLIF(v_line->>'vendor_copy_text',''),
      COALESCE(v_line->'glass_warnings','[]'::jsonb),COALESCE(v_line->'glass_blockers','[]'::jsonb),
      NULLIF(v_line->'glass_override','null'::jsonb),COALESCE(v_line->'glass_units','[]'::jsonb),
      NULLIF(v_line->'glass_calc','null'::jsonb),NULLIF(v_line->>'sidelight_type',''),NULLIF(v_line->>'sidelight_glass',''),
      NULLIF(v_line->>'transom_glass',''),NULLIF(v_line->>'sidelight_measurement_left',''),
      NULLIF(v_line->>'sidelight_measurement_right',''),NULLIF(v_line->>'panel_sidelight_width',''),
      COALESCE(v_line->'panel_sidelights','[]'::jsonb),COALESCE(NULLIF(v_line->'sidelight_specifications','null'::jsonb),'[]'::jsonb),
      NULLIF(v_line->>'transom_t_bar_size',''),NULLIF(v_line->>'transom_glass_type_code',''),NULLIF(v_line->>'transom_custom_glass_description',''),
      COALESCE((v_line->>'include_diagram_on_work_order')::boolean,true),
      v_now,v_now,v_actor,v_actor);
  END LOOP;
  INSERT INTO public.dg_native_job_create_commands(command_id,actor_user_id,request_fingerprint,internal_job_id,created_at)
    VALUES(p_command_id,v_actor,v_request_fingerprint,v_job_id,v_now);
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),'lines',COALESCE((SELECT
    pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index) FROM public.dg_native_job_lines line
    WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb),'idempotent_replay',false)
    FROM public.dg_native_jobs job WHERE job.internal_job_id=v_job_id);
EXCEPTION WHEN unique_violation THEN
  GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
  IF v_constraint='dg_native_jobs_transfer_fingerprint_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_source_fingerprint';
  ELSIF v_constraint='dg_native_jobs_sales_order_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_sales_order';
  ELSIF v_constraint='dg_native_jobs_dg_reference_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_door_go_reference';
  ELSIF v_constraint='dg_native_jobs_legacy_id_unique' THEN RAISE EXCEPTION USING MESSAGE='native_job.duplicate_legacy_job_id';
  ELSE RAISE EXCEPTION USING MESSAGE='native_job.duplicate_legacy_transfer'; END IF;
WHEN check_violation OR not_null_violation OR invalid_text_representation THEN
  RAISE EXCEPTION USING MESSAGE='native_job.validation_failed';
END;
END;
$function$
;
CREATE FUNCTION public.dg_delete_native_job(p_internal_job_id uuid, p_expected_revision bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_job public.dg_native_jobs%ROWTYPE;
  v_booking_ids text[] := ARRAY[]::text[];
  v_deleted_bookings integer := 0;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'native_job.authentication_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor AND profile.active = true
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.active_profile_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor AND profile.active = true AND EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id = v_actor AND p.permission_key = 'administration' AND p.access_level = 'use')
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.manager_required'; END IF;
  IF p_internal_job_id IS NULL OR p_expected_revision IS NULL OR p_expected_revision < 1
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  SELECT * INTO v_job FROM public.dg_native_jobs AS job
  WHERE job.internal_job_id = p_internal_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'native_job.not_found'; END IF;
  IF v_job.revision IS DISTINCT FROM p_expected_revision
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.stale_revision'; END IF;

  PERFORM pg_catalog.set_config('doorgo.manager_job_delete', 'authorized', true);

  SELECT COALESCE(pg_catalog.array_agg(booking.booking_id ORDER BY booking.booking_id), ARRAY[]::text[])
  INTO v_booking_ids
  FROM public.dg_production_bookings AS booking
  WHERE booking.job_id = v_job.visible_identifier;

  DELETE FROM public.dg_production_status_events AS event WHERE event.booking_id = ANY(v_booking_ids);
  DELETE FROM public.dg_production_booking_completion_events AS event WHERE event.booking_id = ANY(v_booking_ids);
  DELETE FROM public.dg_production_booking_moves AS move WHERE move.booking_id = ANY(v_booking_ids);
  DELETE FROM public.dg_calendar_links AS link WHERE link.job_id = v_job.visible_identifier;
  DELETE FROM public.dg_production_bookings AS booking WHERE booking.booking_id = ANY(v_booking_ids);
  GET DIAGNOSTICS v_deleted_bookings = ROW_COUNT;

  DELETE FROM public.dg_native_job_create_commands AS command WHERE command.internal_job_id = p_internal_job_id;
  DELETE FROM public.dg_native_job_lines AS line WHERE line.internal_job_id = p_internal_job_id;
  DELETE FROM public.dg_native_jobs AS job WHERE job.internal_job_id = p_internal_job_id;

  RETURN pg_catalog.jsonb_build_object(
    'internal_job_id', p_internal_job_id,
    'visible_identifier', v_job.visible_identifier,
    'deleted_production_bookings', v_deleted_bookings
  );
END;
END;
$function$
;
CREATE FUNCTION public.dg_effective_module_grants(p_grants jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  WITH levels AS (
    SELECT COALESCE(p_grants->>'administration' = 'use', false) AS admin,
           COALESCE(p_grants->>'calendar', 'none') AS calendar,
           COALESCE(p_grants->>'jobs', 'none') AS jobs
  ), effective AS (
    SELECT admin, calendar,
           CASE WHEN calendar = 'none' THEN 'none'
                WHEN jobs = 'use' AND calendar <> 'use' THEN 'view'
                ELSE jobs END AS jobs,
           jobs = 'use' AND calendar = 'use'
             AND p_grants->>'production' = 'use'
             AND p_grants->>'production_checkpoints' = 'use' AS production
    FROM levels
  )
  SELECT jsonb_build_object(
    'administration', CASE WHEN admin THEN 'use' ELSE 'none' END,
    'settings', CASE WHEN admin THEN 'use' ELSE 'none' END,
    'users', CASE WHEN admin THEN 'use' ELSE 'none' END,
    'calendar', CASE WHEN admin THEN 'use' ELSE calendar END,
    'jobs', CASE WHEN admin THEN 'use' ELSE jobs END,
    'production', CASE WHEN admin OR production THEN 'use' ELSE 'none' END,
    'production_checkpoints', CASE WHEN admin OR production THEN 'use' ELSE 'none' END,
    'documents', CASE WHEN admin THEN 'use' ELSE COALESCE(p_grants->>'documents', 'none') END,
    'tools', 'use', 'reports', 'none')
  FROM effective;
$function$
;
CREATE FUNCTION public.dg_enforce_native_job_identity_immutability()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF OLD.origin IS DISTINCT FROM NEW.origin
    OR OLD.legacy_job_id IS DISTINCT FROM NEW.legacy_job_id
    OR OLD.legacy_identifier_kind IS DISTINCT FROM NEW.legacy_identifier_kind
    OR OLD.transfer_source_system IS DISTINCT FROM NEW.transfer_source_system
    OR OLD.transfer_schema IS DISTINCT FROM NEW.transfer_schema
    OR OLD.transfer_version IS DISTINCT FROM NEW.transfer_version
    OR OLD.transfer_source_identifier_kind IS DISTINCT FROM NEW.transfer_source_identifier_kind
    OR OLD.transfer_source_identifier_value IS DISTINCT FROM NEW.transfer_source_identifier_value
    OR OLD.transfer_source_saved_at IS DISTINCT FROM NEW.transfer_source_saved_at
    OR OLD.transfer_exported_at IS DISTINCT FROM NEW.transfer_exported_at
    OR OLD.transfer_source_fingerprint IS DISTINCT FROM NEW.transfer_source_fingerprint
  THEN RAISE EXCEPTION USING MESSAGE='native_job.immutable_provenance'; END IF;
  IF NEW.biztrack_sales_order IS NOT NULL THEN
    NEW.visible_identifier:=NEW.biztrack_sales_order; NEW.visible_identifier_kind:='biztrack_sales_order';
  ELSIF NEW.door_go_reference IS NOT NULL THEN
    NEW.visible_identifier:=NEW.door_go_reference; NEW.visible_identifier_kind:='door_go_reference';
  ELSE
    NEW.visible_identifier:=NEW.legacy_job_id; NEW.visible_identifier_kind:='legacy_job_id';
  END IF;
  RETURN NEW;
END;
$function$
;
CREATE FUNCTION public.dg_fulfillment_day_order(p_date date, p_exclude uuid DEFAULT NULL::uuid)
 RETURNS bigint
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 FROM(
    SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_date AND b.deleted_at IS NULL AND b.cancelled_at IS NULL
    UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_date AND i.deleted_at IS NULL AND i.item_id IS DISTINCT FROM p_exclude
  )x
$function$
;
CREATE FUNCTION public.dg_get_native_job(p_internal_job_id uuid, p_include_archived boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid(); v_result jsonb;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles AS profile WHERE profile.user_id=v_actor AND profile.active=true)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS permission WHERE permission.user_id=v_actor
    AND permission.permission_key='jobs' AND permission.access_level IN ('view','use'))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.permission_required'; END IF;
  SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),
    'lines',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
      FROM public.dg_native_job_lines AS line WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb))
    INTO v_result FROM public.dg_native_jobs AS job
    WHERE job.internal_job_id=p_internal_job_id AND (COALESCE(p_include_archived,false) OR job.archived_at IS NULL);
  IF v_result IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.not_found'; END IF;
  RETURN v_result;
END;
END;
$function$
;
CREATE FUNCTION public.dg_gregorian_easter(p_year integer)
 RETURNS date
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$DECLARE a integer;b integer;c integer;d integer;e integer;f integer;g integer;h integer;i integer;k integer;l integer;m integer;month integer;day integer;BEGIN a:=p_year%19;b:=p_year/100;c:=p_year%100;d:=b/4;e:=b%4;f:=(b+8)/25;g:=(b-f+1)/3;h:=(19*a+b-d-g+15)%30;i:=c/4;k:=c%4;l:=(32+2*e+2*i-h-k)%7;m:=(a+11*h+22*l)/451;month:=(h+l-7*m+114)/31;day:=((h+l-7*m+114)%31)+1;RETURN pg_catalog.make_date(p_year,month,day);END$function$
;
CREATE FUNCTION public.dg_guard_administrator_profile()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF TG_OP = 'DELETE' THEN
    PERFORM public.dg_guard_last_administrator(OLD.user_id);
    RETURN OLD;
  END IF;
  IF OLD.active AND NOT NEW.active THEN
    PERFORM public.dg_guard_last_administrator(OLD.user_id);
  END IF;
  RETURN NEW;
END $function$
;
CREATE FUNCTION public.dg_guard_last_administrator(p_user_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
BEGIN
  -- Serialize the guard across permission and profile changes.
  UPDATE public.dg_administration_guard SET revision = revision + 1 WHERE singleton;
  IF EXISTS (
    SELECT 1 FROM public.dg_user_profiles p JOIN public.dg_permission_assignments a USING (user_id)
    WHERE p.user_id = p_user_id AND p.active AND a.grants->>'administration' = 'use'
  ) AND NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles p JOIN public.dg_permission_assignments a USING (user_id)
    WHERE p.user_id <> p_user_id AND p.active AND NOT p.must_change_password
      AND a.grants->>'administration' = 'use'
  ) THEN RAISE EXCEPTION 'users.last_administrator'; END IF;
END $function$
;
CREATE FUNCTION public.dg_job_production_is_complete(p_job_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  SELECT j.lifecycle_stage = 'Confirmed Job' AND COALESCE((
    SELECT bool_and(b.completed_at IS NOT NULL)
    FROM public.dg_production_bookings b
    WHERE (b.linked_internal_job_id = j.internal_job_id
      OR (b.linked_internal_job_id IS NULL AND b.job_id = j.visible_identifier))
      AND b.booking_kind = 'production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL
  ), false)
  FROM public.dg_native_jobs j
  WHERE j.internal_job_id = p_job_id AND j.archived_at IS NULL;
$function$
;
CREATE FUNCTION public.dg_list_native_jobs(p_include_archived boolean DEFAULT false, p_limit integer DEFAULT 50, p_cursor_updated_at timestamp with time zone DEFAULT NULL::timestamp with time zone, p_cursor_internal_job_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid(); v_candidates jsonb; v_items jsonb; v_has_more boolean;
  v_next_updated_at timestamptz; v_next_job_id uuid;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.authentication_required'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles profile WHERE profile.user_id=v_actor AND profile.active=true)
  THEN RAISE EXCEPTION USING MESSAGE='native_job.active_profile_required'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions permission WHERE permission.user_id=v_actor
    AND permission.permission_key='jobs' AND permission.access_level IN ('view','use'))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.permission_required'; END IF;
  IF p_limit IS NULL OR p_limit<1 OR p_limit>100 OR ((p_cursor_updated_at IS NULL)<>(p_cursor_internal_job_id IS NULL))
  THEN RAISE EXCEPTION USING MESSAGE='native_job.validation_failed'; END IF;
  SELECT COALESCE(pg_catalog.jsonb_agg(item ORDER BY item_updated_at DESC,item_job_id DESC),'[]'::jsonb) INTO v_candidates FROM(
    SELECT pg_catalog.jsonb_build_object('internal_job_id',job.internal_job_id,'biztrack_sales_order',job.biztrack_sales_order,
      'door_go_reference',job.door_go_reference,'legacy_job_id',job.legacy_job_id,
      'legacy_identifier_kind',job.legacy_identifier_kind,'visible_identifier',job.visible_identifier,
      'visible_identifier_kind',job.visible_identifier_kind,'origin',job.origin,'revision',job.revision,
      'lifecycle_stage',job.lifecycle_stage,'customer',job.customer,'site_address',job.site_address,'salesperson',job.salesperson,'is_complete',COALESCE(public.dg_job_production_is_complete(job.internal_job_id),false),
      'archived_at',job.archived_at,'created_at',job.created_at,'updated_at',job.updated_at,
      'active_line_count',(SELECT pg_catalog.count(*) FROM public.dg_native_job_lines line WHERE line.internal_job_id=job.internal_job_id AND line.line_status='Active'),
      'archived_line_count',(SELECT pg_catalog.count(*) FROM public.dg_native_job_lines line WHERE line.internal_job_id=job.internal_job_id AND line.line_status='Archived')) item,
      job.updated_at item_updated_at,job.internal_job_id item_job_id FROM public.dg_native_jobs job
    WHERE job.origin IN ('native','legacy_transfer') AND (COALESCE(p_include_archived,false) OR job.archived_at IS NULL)
      AND (p_cursor_updated_at IS NULL OR job.updated_at<p_cursor_updated_at
        OR (job.updated_at=p_cursor_updated_at AND job.internal_job_id<p_cursor_internal_job_id))
    ORDER BY job.updated_at DESC,job.internal_job_id DESC LIMIT p_limit+1) candidates;
  v_has_more:=pg_catalog.jsonb_array_length(v_candidates)>p_limit;
  SELECT COALESCE(pg_catalog.jsonb_agg(element ORDER BY ordinal),'[]'::jsonb) INTO v_items
    FROM pg_catalog.jsonb_array_elements(v_candidates) WITH ORDINALITY candidate(element,ordinal) WHERE ordinal<=p_limit;
  IF v_has_more THEN v_next_updated_at:=(v_items->(pg_catalog.jsonb_array_length(v_items)-1)->>'updated_at')::timestamptz;
    v_next_job_id:=(v_items->(pg_catalog.jsonb_array_length(v_items)-1)->>'internal_job_id')::uuid; END IF;
  RETURN pg_catalog.jsonb_build_object('items',v_items,'page',pg_catalog.jsonb_build_object('limit',p_limit,
    'has_more',v_has_more,'next_cursor_updated_at',v_next_updated_at,'next_cursor_internal_job_id',v_next_job_id));
END;
END;
$function$
;
CREATE FUNCTION public.dg_password_deactivate(p_user_id uuid)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE s public.dg_password_setup_state%ROWTYPE;
BEGIN
  s := public.dg_password_lock_state(p_user_id);
  -- Even an already-inactive employee gets a new generation to fence reactivation.
  UPDATE public.dg_password_operations SET state='superseded',settled_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id AND state='pending';
  UPDATE public.dg_password_setup_state SET generation=generation+1,setup_required=true,reset_pending=false
    WHERE user_id=p_user_id RETURNING * INTO s;
  UPDATE public.dg_user_profiles SET active=false,must_change_password=true,updated_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id;
  -- Reserved/unknown operations are never released by deactivation.
  RETURN s.generation;
END $function$
;
CREATE FUNCTION public.dg_password_employee_snapshot(p_user_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT pg_catalog.jsonb_build_object(
    'user_id', p.user_id, 'active', p.active, 'must_change_password', p.must_change_password,
    'generation', COALESCE(s.generation,1)::text,
    'setup_required', COALESCE(s.setup_required,p.must_change_password),
    'reset_pending', COALESCE(s.reset_pending,false),
    'unresolved', (SELECT pg_catalog.to_jsonb(o) FROM public.dg_password_operations o
      WHERE o.user_id=p.user_id AND o.state IN ('reserved','unknown')),
    'completion', (SELECT pg_catalog.to_jsonb(o) FROM public.dg_password_operations o
      WHERE o.user_id=p.user_id AND o.generation=s.generation AND o.kind='employee_setup'
        AND o.state='succeeded' AND o.outcome='succeeded'
      ORDER BY o.created_at DESC,o.operation_id LIMIT 1)
  ) FROM public.dg_user_profiles p
  LEFT JOIN public.dg_password_setup_state s ON s.user_id=p.user_id
  WHERE p.user_id=p_user_id;
$function$
;
CREATE FUNCTION public.dg_password_finish(p_user_id uuid, p_operation_id uuid, p_outcome text)
 RETURNS dg_password_operations
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT public.dg_password_settle(p_user_id,p_operation_id,p_outcome,NULL);
$function$
;
CREATE FUNCTION public.dg_password_lock_state(p_user_id uuid)
 RETURNS dg_password_setup_state
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE profile public.dg_user_profiles%ROWTYPE; result public.dg_password_setup_state%ROWTYPE;
BEGIN
  SELECT * INTO profile FROM public.dg_user_profiles WHERE user_id=p_user_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'password.user_not_found'; END IF;
  INSERT INTO public.dg_password_setup_state(user_id,setup_required)
    VALUES(p_user_id,profile.must_change_password) ON CONFLICT(user_id) DO NOTHING;
  SELECT * INTO result FROM public.dg_password_setup_state WHERE user_id=p_user_id FOR UPDATE;
  RETURN result;
END $function$
;
CREATE FUNCTION public.dg_password_reconcile(p_user_id uuid, p_operation_id uuid, p_outcome text, p_evidence_reference text)
 RETURNS dg_password_operations
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF p_evidence_reference IS NULL OR length(btrim(p_evidence_reference)) NOT BETWEEN 1 AND 200 THEN
    RAISE EXCEPTION 'password.evidence_required';
  END IF;
  RETURN public.dg_password_settle(p_user_id,p_operation_id,p_outcome,p_evidence_reference);
END $function$
;
CREATE FUNCTION public.dg_password_request_reactivation(p_user_id uuid, p_operation_id uuid)
 RETURNS dg_password_operations
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE s public.dg_password_setup_state%ROWTYPE; op public.dg_password_operations%ROWTYPE;
BEGIN
  s := public.dg_password_lock_state(p_user_id);
  SELECT * INTO op FROM public.dg_password_operations WHERE operation_id=p_operation_id;
  IF FOUND THEN
    IF op.user_id<>p_user_id OR op.kind<>'reactivation' THEN RAISE EXCEPTION 'password.operation_mismatch'; END IF;
    RETURN op;
  END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=p_user_id AND NOT active) THEN
    RAISE EXCEPTION 'password.inactive_target_required';
  END IF;
  UPDATE public.dg_password_operations SET state='superseded',settled_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id AND state='pending';
  UPDATE public.dg_password_setup_state SET generation=generation+1,setup_required=true,reset_pending=true
    WHERE user_id=p_user_id RETURNING * INTO s;
  UPDATE public.dg_user_profiles SET must_change_password=true,updated_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id;
  INSERT INTO public.dg_password_operations(operation_id,user_id,generation,kind,state)
    VALUES(p_operation_id,p_user_id,s.generation,'reactivation','pending') RETURNING * INTO op;
  RETURN op;
END $function$
;
CREATE FUNCTION public.dg_password_request_reset(p_user_id uuid, p_operation_id uuid)
 RETURNS dg_password_operations
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE s public.dg_password_setup_state%ROWTYPE; op public.dg_password_operations%ROWTYPE;
BEGIN
  s := public.dg_password_lock_state(p_user_id);
  SELECT * INTO op FROM public.dg_password_operations WHERE operation_id=p_operation_id;
  IF FOUND THEN
    IF op.user_id<>p_user_id OR op.kind<>'admin_reset' THEN RAISE EXCEPTION 'password.operation_mismatch'; END IF;
    RETURN op;
  END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=p_user_id AND active) THEN
    RAISE EXCEPTION 'password.inactive_user';
  END IF;
  UPDATE public.dg_password_operations SET state='superseded',settled_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id AND state='pending';
  UPDATE public.dg_password_setup_state SET generation=generation+1,setup_required=true,reset_pending=true
    WHERE user_id=p_user_id RETURNING * INTO s;
  UPDATE public.dg_user_profiles SET must_change_password=true,updated_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id;
  INSERT INTO public.dg_password_operations(operation_id,user_id,generation,kind,state)
    VALUES(p_operation_id,p_user_id,s.generation,'admin_reset','pending') RETURNING * INTO op;
  RETURN op;
END $function$
;
CREATE FUNCTION public.dg_password_require_change(p_user_id uuid)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE s public.dg_password_setup_state%ROWTYPE;
BEGIN
  s := public.dg_password_lock_state(p_user_id);
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=p_user_id AND active) THEN
    RAISE EXCEPTION 'password.inactive_user';
  END IF;
  -- Do not cancel, supersede or strand an existing administrative reset.
  IF s.reset_pending THEN RAISE EXCEPTION 'password.reset_pending'; END IF;
  UPDATE public.dg_password_setup_state SET generation=generation+1,setup_required=true
    WHERE user_id=p_user_id RETURNING * INTO s;
  UPDATE public.dg_user_profiles SET must_change_password=true,updated_at=pg_catalog.clock_timestamp()
    WHERE user_id=p_user_id;
  -- Existing reserved/unknown writes remain unresolved, including older generations.
  -- Every successful invocation advances once; retries are safe but not idempotent.
  RETURN s.generation;
END $function$
;
CREATE FUNCTION public.dg_password_reserve(p_user_id uuid, p_operation_id uuid, p_generation bigint, p_kind text)
 RETURNS dg_password_operations
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE s public.dg_password_setup_state%ROWTYPE; op public.dg_password_operations%ROWTYPE;
BEGIN
  s := public.dg_password_lock_state(p_user_id);
  IF p_generation IS NULL OR p_generation<>s.generation THEN RAISE EXCEPTION 'password.stale_generation'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=p_user_id
    AND active=(p_kind IS DISTINCT FROM 'reactivation')) THEN
    RAISE EXCEPTION 'password.inactive_user';
  END IF;
  IF p_kind IS NULL OR p_kind NOT IN ('employee_setup','admin_reset','reactivation') THEN RAISE EXCEPTION 'password.invalid_kind'; END IF;
  IF EXISTS(SELECT 1 FROM public.dg_password_operations WHERE user_id=p_user_id AND state IN ('reserved','unknown')) THEN
    RAISE EXCEPTION 'password.write_unresolved';
  END IF;
  IF p_kind='employee_setup' THEN
    IF NOT s.setup_required OR s.reset_pending THEN RAISE EXCEPTION 'password.setup_unavailable'; END IF;
    INSERT INTO public.dg_password_operations(operation_id,user_id,generation,kind,state)
      VALUES(p_operation_id,p_user_id,s.generation,p_kind,'reserved') RETURNING * INTO op;
  ELSE
    SELECT * INTO op FROM public.dg_password_operations WHERE operation_id=p_operation_id;
    IF NOT FOUND OR op.user_id<>p_user_id OR op.generation<>s.generation OR op.kind<>p_kind
      OR op.state<>'pending' OR NOT s.reset_pending THEN RAISE EXCEPTION 'password.operation_mismatch'; END IF;
    UPDATE public.dg_password_operations SET state='reserved' WHERE operation_id=p_operation_id RETURNING * INTO op;
  END IF;
  RETURN op;
END $function$
;
CREATE FUNCTION public.dg_password_settle(p_user_id uuid, p_operation_id uuid, p_outcome text, p_reconciliation text)
 RETURNS dg_password_operations
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE s public.dg_password_setup_state%ROWTYPE; op public.dg_password_operations%ROWTYPE; final_state text;
BEGIN
  s := public.dg_password_lock_state(p_user_id);
  SELECT * INTO op FROM public.dg_password_operations WHERE operation_id=p_operation_id;
  IF NOT FOUND OR op.user_id<>p_user_id THEN RAISE EXCEPTION 'password.operation_mismatch'; END IF;
  IF p_outcome IS NULL OR p_outcome NOT IN ('succeeded','failed','unknown') THEN RAISE EXCEPTION 'password.invalid_outcome'; END IF;
  IF p_reconciliation IS NOT NULL AND (length(btrim(p_reconciliation)) NOT BETWEEN 1 AND 200 OR p_outcome='unknown') THEN
    RAISE EXCEPTION 'password.invalid_reconciliation';
  END IF;
  IF op.state IN ('succeeded','failed','superseded') THEN
    IF op.outcome IS DISTINCT FROM p_outcome THEN RAISE EXCEPTION 'password.conflicting_outcome'; END IF;
    RETURN op; -- Never reapply completion to a newer generation.
  END IF;
  IF op.state='pending' THEN RAISE EXCEPTION 'password.not_reserved'; END IF;
  IF op.state='unknown' AND p_outcome<>'unknown' AND p_reconciliation IS NULL THEN
    RAISE EXCEPTION 'password.reconciliation_required';
  END IF;
  IF p_outcome='unknown' THEN
    UPDATE public.dg_password_operations SET state='unknown' WHERE operation_id=p_operation_id RETURNING * INTO op;
    RETURN op;
  END IF;
  final_state := p_outcome;
  IF p_outcome='succeeded' AND (op.generation<>s.generation OR NOT EXISTS(
    SELECT 1 FROM public.dg_user_profiles WHERE user_id=p_user_id AND active=(op.kind<>'reactivation'))
    OR (op.kind='reactivation' AND (NOT s.reset_pending OR NOT s.setup_required))) THEN final_state := 'superseded'; END IF;
  UPDATE public.dg_password_operations SET state=final_state,outcome=p_outcome,
    reconciliation_reference=p_reconciliation,settled_at=pg_catalog.clock_timestamp()
    WHERE operation_id=p_operation_id RETURNING * INTO op;
  IF final_state='succeeded' THEN
    IF op.kind='employee_setup' AND NOT s.reset_pending THEN
      UPDATE public.dg_password_setup_state SET setup_required=false WHERE user_id=p_user_id;
      UPDATE public.dg_user_profiles SET must_change_password=false,
        password_changed_at=op.settled_at,updated_at=op.settled_at WHERE user_id=p_user_id;
    ELSIF op.kind='reactivation' THEN
      UPDATE public.dg_password_setup_state SET reset_pending=false,setup_required=true WHERE user_id=p_user_id;
      UPDATE public.dg_user_profiles SET active=true,must_change_password=true,updated_at=op.settled_at WHERE user_id=p_user_id;
    ELSIF op.kind='admin_reset' THEN
      UPDATE public.dg_password_setup_state SET reset_pending=false WHERE user_id=p_user_id;
    END IF;
  END IF;
  -- Failed resets retain reset_pending: request a NEW reset to retry, never reuse dispatch IDs.
  RETURN op;
END $function$
;
CREATE FUNCTION public.dg_recalculate_capacity_exception_date(p_location text, p_date date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE r public.dg_daily_capacity%ROWTYPE;base_available numeric;base_deduction numeric;away numeric;special numeric;override_value numeric;closed boolean;created boolean:=false;BEGIN
 SELECT * INTO r FROM public.dg_daily_capacity WHERE production_date=p_date FOR UPDATE;special:=public.dg_special_day_capacity(p_location,p_date);override_value:=public.dg_capacity_override_value(p_location,p_date);closed:=public.dg_capacity_exception_is_closed(p_location,p_date);
 IF NOT FOUND THEN IF special IS NULL AND override_value IS NULL THEN RETURN;END IF;PERFORM pg_catalog.set_config('doorgo.capacity_exception_recalc','1',true);INSERT INTO public.dg_daily_capacity(production_date,available_hours,staff_capacity_hours,deduction_hours,capacity_source,is_closed,notes,details,source_system,calculated_at)VALUES(p_date,NULL,NULL,0,'unknown',false,NULL,pg_catalog.jsonb_build_object('native_capacity_created_for_exception',true),'native-manager-exception',pg_catalog.clock_timestamp());SELECT * INTO r FROM public.dg_daily_capacity WHERE production_date=p_date FOR UPDATE;created:=true;END IF;
 base_available:=CASE WHEN COALESCE((r.details->>'native_capacity_layers_applied')::boolean,false)THEN (r.details->>'native_capacity_bridge_available_hours')::numeric WHEN COALESCE((r.details->>'native_staff_away_applied')::boolean,false)THEN (r.details->>'native_staff_away_baseline_available_hours')::numeric WHEN r.capacity_source='closure'AND NULLIF(r.details->>'calculated_available_hours','')IS NOT NULL THEN(r.details->>'calculated_available_hours')::numeric ELSE r.available_hours END;
 base_deduction:=CASE WHEN COALESCE((r.details->>'native_capacity_layers_applied')::boolean,false)THEN COALESCE((r.details->>'native_capacity_bridge_deduction_hours')::numeric,0)WHEN COALESCE((r.details->>'native_staff_away_applied')::boolean,false)THEN COALESCE((r.details->>'native_staff_away_baseline_deduction_hours')::numeric,0)ELSE COALESCE(r.deduction_hours,0)END;away:=public.dg_staff_away_deduction(p_location,p_date);
 IF special IS NULL AND override_value IS NULL AND NOT closed AND COALESCE((r.details->>'native_capacity_created_for_exception')::boolean,false)THEN DELETE FROM public.dg_daily_capacity WHERE production_date=p_date;RETURN;END IF;
 PERFORM pg_catalog.set_config('doorgo.capacity_exception_recalc','1',true);UPDATE public.dg_daily_capacity SET available_hours=CASE WHEN override_value IS NOT NULL THEN override_value WHEN closed THEN 0 WHEN special IS NOT NULL THEN special WHEN base_available IS NULL THEN NULL ELSE GREATEST(0::numeric,base_available-away)END,staff_capacity_hours=CASE WHEN special IS NOT NULL THEN special ELSE r.staff_capacity_hours END,deduction_hours=CASE WHEN special IS NOT NULL THEN base_deduction ELSE base_deduction+away END,capacity_source=CASE WHEN override_value IS NOT NULL THEN'override'WHEN closed THEN'closure'WHEN base_available IS NULL AND special IS NULL THEN'unknown'ELSE'calculated'END,is_closed=closed AND override_value IS NULL,notes=COALESCE((SELECT o.reason FROM public.dg_capacity_overrides o WHERE o.company_location=p_location AND o.override_date=p_date),r.notes),details=COALESCE(r.details,'{}'::jsonb)||pg_catalog.jsonb_build_object('native_capacity_layers_applied',true,'native_capacity_bridge_available_hours',base_available,'native_capacity_bridge_deduction_hours',base_deduction,'native_staff_away_deduction_hours',away,'native_special_day_capacity',special,'native_capacity_closed',closed,'native_capacity_override',override_value),updated_at=pg_catalog.clock_timestamp()WHERE production_date=p_date;END$function$
;
CREATE FUNCTION public.dg_recalculate_capacity_exception_range(p_location text, p_start date, p_end date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE d date;BEGIN IF p_end<p_start OR p_end-p_start>366 THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_range';END IF;FOR d IN SELECT x::date FROM pg_catalog.generate_series(p_start,p_end,'1 day'::interval)x LOOP PERFORM public.dg_recalculate_capacity_exception_date(p_location,d);END LOOP;END$function$
;
CREATE FUNCTION public.dg_recalculate_staff_away_capacity(p_location text, p_start date, p_end date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$BEGIN PERFORM public.dg_recalculate_capacity_exception_range(p_location,p_start,p_end);END$function$
;
CREATE FUNCTION public.dg_refresh_effective_module_grants(p_user_id uuid, p_grants jsonb)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  INSERT INTO public.dg_user_permissions(user_id, permission_key, access_level)
  SELECT p_user_id, key, value FROM jsonb_each_text(public.dg_effective_module_grants(p_grants))
  ON CONFLICT (user_id, permission_key) DO UPDATE
  SET access_level = EXCLUDED.access_level, updated_at = now();
$function$
;
CREATE FUNCTION public.dg_regional_holiday_candidates(p_region text, p_year integer)
 RETURNS TABLE(holiday_key text, holiday_name text, holiday_date date)
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
WITH dates AS(SELECT pg_catalog.make_date(p_year,1,1)new_year,pg_catalog.make_date(p_year,2,1)feb,public.dg_gregorian_easter(p_year)easter,pg_catalog.make_date(p_year,5,24)may24,pg_catalog.make_date(p_year,7,1)july1,pg_catalog.make_date(p_year,8,1)aug,pg_catalog.make_date(p_year,9,1)sep,pg_catalog.make_date(p_year,9,30)truth,pg_catalog.make_date(p_year,10,1)oct,pg_catalog.make_date(p_year,11,11)remembrance,pg_catalog.make_date(p_year,12,25)christmas)
SELECT v.key,v.name,v.day FROM dates d CROSS JOIN LATERAL(VALUES('new_year','New Year''s Day',d.new_year),('family_day','Family Day',d.feb+((8-EXTRACT(DOW FROM d.feb)::integer)%7+14)),('good_friday','Good Friday',d.easter-2),('victoria_day','Victoria Day',d.may24-((EXTRACT(DOW FROM d.may24)::integer+6)%7)),('canada_day','Canada Day',CASE WHEN EXTRACT(DOW FROM d.july1)=0 THEN d.july1+1 ELSE d.july1 END),('bc_day','B.C. Day',d.aug+((8-EXTRACT(DOW FROM d.aug)::integer)%7)),('labour_day','Labour Day',d.sep+((8-EXTRACT(DOW FROM d.sep)::integer)%7)),('truth_reconciliation','National Day for Truth and Reconciliation',d.truth),('thanksgiving','Thanksgiving Day',d.oct+((8-EXTRACT(DOW FROM d.oct)::integer)%7+7)),('remembrance','Remembrance Day',d.remembrance),('christmas','Christmas Day',d.christmas))v(key,name,day)WHERE p_region='CA-BC'$function$
;
CREATE FUNCTION public.dg_require_business_access()
 RETURNS void
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NOT public.dg_business_eligible() THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='business.access_required';
  END IF;
END;
$function$
;
CREATE FUNCTION public.dg_sales_order_family(p_sales_order text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE STRICT
 SET search_path TO ''
AS $function$
  SELECT CASE WHEN pg_catalog.btrim(p_sales_order) !~ '^[0-9]+$' THEN NULL
    WHEN pg_catalog.right(pg_catalog.btrim(p_sales_order),1)::integer BETWEEN 0 AND 4 THEN pg_catalog.left(pg_catalog.btrim(p_sales_order),-1)||'0'
    ELSE pg_catalog.left(pg_catalog.btrim(p_sales_order),-1)||'5' END
$function$
;
CREATE FUNCTION public.dg_settings_scope(p_require_use boolean)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid();v_location text;
BEGIN
 IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='manager.authentication_required';END IF;
 SELECT COALESCE(NULLIF(pg_catalog.btrim(p.company_location),''),'default') INTO v_location FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true;
 IF v_location IS NULL THEN RAISE EXCEPTION USING MESSAGE='manager.active_profile_required';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='settings' AND (p.access_level='use' OR (NOT p_require_use AND p.access_level='view'))) THEN RAISE EXCEPTION USING MESSAGE='manager.permission_required';END IF;
 RETURN v_location;
END;
END;
$function$
;
CREATE FUNCTION public.dg_special_day_capacity(p_location text, p_date date)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$SELECT COALESCE(pg_catalog.sum(s.productive_hours),0)FROM public.dg_special_days d LEFT JOIN public.dg_special_day_staff s ON s.special_day_id=d.special_day_id WHERE d.company_location=p_location AND d.special_date=p_date AND d.deleted_at IS NULL GROUP BY d.special_day_id$function$
;
CREATE FUNCTION public.dg_staff_away_deduction(p_location text, p_date date)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT CASE WHEN public.dg_staff_away_is_working_day(p_location,p_date) THEN COALESCE((
    SELECT pg_catalog.sum(CASE WHEN a.away_mode='partial' THEN a.partial_drag_hours ELSE public.dg_staff_away_full_day_impact(a.staff_id,p_date) END)
    FROM public.dg_staff_away_periods a
    JOIN public.dg_capacity_staff s ON s.staff_id=a.staff_id AND s.company_location=a.company_location
    WHERE a.company_location=p_location AND a.deleted_at IS NULL AND s.active
      AND p_date BETWEEN a.start_date AND a.end_date
  ),0) ELSE 0 END
$function$
;
CREATE FUNCTION public.dg_staff_away_full_day_impact(p_staff_id uuid, p_date date)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT COALESCE((
    SELECT COALESCE(w.productive_hours,w.away_impact_hours)
    FROM public.dg_staff_capacity_versions v
    JOIN public.dg_staff_capacity_weekdays w ON w.capacity_version_id=v.capacity_version_id
    WHERE v.capacity_version_id=(
      SELECT latest.capacity_version_id FROM public.dg_staff_capacity_versions latest
      WHERE latest.staff_id=p_staff_id AND latest.effective_from<=p_date
      ORDER BY latest.effective_from DESC LIMIT 1
    ) AND w.weekday=(EXTRACT(DOW FROM p_date))::smallint
  ),0)
$function$
;
CREATE FUNCTION public.dg_staff_away_is_working_day(p_location text, p_date date)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  SELECT EXISTS(
    SELECT 1 FROM public.dg_company_workweek_weekdays w
    WHERE w.workweek_version_id=(
      SELECT v.workweek_version_id FROM public.dg_company_workweek_versions v
      WHERE v.company_location=p_location AND v.effective_from<=p_date
      ORDER BY v.effective_from DESC LIMIT 1
    ) AND w.weekday=(EXTRACT(DOW FROM p_date))::smallint
  )
$function$
;
CREATE FUNCTION public.dg_staff_away_legacy_roster_key(p_location text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE STRICT
 SET search_path TO ''
AS $function$
  SELECT CASE p_location
    WHEN 'Central Door & Window' THEN 'default'
    WHEN 'Central Door' THEN 'default'
    ELSE p_location
  END;
$function$
;
CREATE FUNCTION public.dg_staff_away_scope(p_require_use boolean)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid();v_location text;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='staff_away.authentication_required';END IF;
  SELECT COALESCE(NULLIF(pg_catalog.btrim(p.company_location),''),'default') INTO v_location
  FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true;
  IF v_location IS NULL THEN RAISE EXCEPTION USING MESSAGE='staff_away.active_profile_required';END IF;
  IF NOT EXISTS(
    SELECT 1 FROM public.dg_user_permissions p
    WHERE p.user_id=v_actor AND ((p_require_use AND p.permission_key='calendar' AND p.access_level='use')
        OR (NOT p_require_use AND p.permission_key IN ('calendar','production') AND p.access_level IN ('view','use')))
  ) THEN RAISE EXCEPTION USING MESSAGE='staff_away.permission_required';END IF;
  RETURN v_location;
END;
END;
$function$
;
CREATE FUNCTION public.dg_staff_away_write_location(p_staff_id uuid, p_period_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
DECLARE v_location text := public.dg_staff_away_legacy_roster_key(public.dg_staff_away_scope(true));
BEGIN
  IF EXISTS (SELECT 1 FROM public.dg_user_permissions
             WHERE user_id = auth.uid() AND permission_key = 'administration' AND access_level = 'use') THEN
    IF p_period_id IS NOT NULL THEN
      SELECT company_location INTO v_location FROM public.dg_staff_away_periods
      WHERE period_id = p_period_id AND deleted_at IS NULL;
    ELSE
      SELECT company_location INTO v_location FROM public.dg_capacity_staff WHERE staff_id = p_staff_id;
    END IF;
  END IF;
  RETURN v_location;
END $function$
;
CREATE FUNCTION public.dg_update_native_door_labels(p_internal_job_id uuid, p_line_id uuid, p_changes jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  actor uuid := auth.uid();
  job public.dg_native_jobs%ROWTYPE;
  line public.dg_native_job_lines%ROWTYPE;
  entry record;
  metadata_key text;
  current_value jsonb;
  desired_value jsonb;
  next_calc jsonb;
BEGIN
  IF actor IS NULL THEN RAISE EXCEPTION 'native_job.authentication_required'; END IF;
  -- Match normal save lock order: active profile, parent job, then door line.
  PERFORM 1 FROM public.dg_user_profiles p WHERE p.user_id=actor AND p.active=true FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'native_job.active_profile_required'; END IF;
  PERFORM public.dg_require_business_access();
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p
    WHERE p.user_id=actor AND p.permission_key='jobs' AND p.access_level='use')
  THEN RAISE EXCEPTION 'native_job.permission_required'; END IF;
  IF p_internal_job_id IS NULL OR p_line_id IS NULL OR p_changes IS NULL
    OR pg_catalog.jsonb_typeof(p_changes)<>'object' OR p_changes='{}'::jsonb
  THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;

  SELECT * INTO job FROM public.dg_native_jobs j WHERE j.internal_job_id=p_internal_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'native_job.not_found'; END IF;
  IF job.archived_at IS NOT NULL THEN RAISE EXCEPTION 'native_job.archived'; END IF;
  SELECT * INTO line FROM public.dg_native_job_lines l
    WHERE l.internal_job_id=p_internal_job_id AND l.line_id=p_line_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'native_job.not_found'; END IF;

  next_calc := COALESCE(line.glass_calc,'{}'::jsonb);
  FOR entry IN SELECT * FROM pg_catalog.jsonb_each(p_changes) LOOP
    IF entry.key NOT IN ('doorId','productCode','doorSlabSku','individualDoorIds') OR pg_catalog.jsonb_typeof(entry.value)<>'object'
    THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
    IF NOT (entry.value ? 'expected' AND entry.value ? 'value')
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(entry.value) AS k WHERE k NOT IN ('expected','value'))

    THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
    IF entry.key='individualDoorIds' THEN
      IF pg_catalog.jsonb_typeof(entry.value->'expected')<>'array' OR pg_catalog.jsonb_typeof(entry.value->'value')<>'array'
      THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
      IF pg_catalog.jsonb_array_length(entry.value->'expected')>500 OR pg_catalog.jsonb_array_length(entry.value->'value')>500
        OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(entry.value->'expected') AS v WHERE pg_catalog.jsonb_typeof(v)<>'string')
        OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(entry.value->'value') AS v WHERE pg_catalog.jsonb_typeof(v)<>'string')
      THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
      metadata_key := 'labelIndividualDoorIds';
      current_value := COALESCE(next_calc->metadata_key,'[]'::jsonb);
      desired_value := entry.value->'value';
    ELSE
      IF pg_catalog.jsonb_typeof(entry.value->'expected') NOT IN ('string','null')
        OR pg_catalog.jsonb_typeof(entry.value->'value') NOT IN ('string','null')
      THEN RAISE EXCEPTION 'native_job.validation_failed'; END IF;
      metadata_key := CASE entry.key WHEN 'doorId' THEN 'labelDoorId' WHEN 'doorSlabSku' THEN 'labelSlabSku' ELSE 'labelProductCode' END;
      current_value := COALESCE(next_calc->metadata_key,'null'::jsonb);
      desired_value := CASE WHEN entry.value->'value'='""'::jsonb THEN 'null'::jsonb ELSE entry.value->'value' END;
    END IF;
    -- A retry after a lost response succeeds when the requested value is present.
    -- Different fields can be edited concurrently without overwriting each other.
    IF current_value IS DISTINCT FROM entry.value->'expected'
      AND current_value IS DISTINCT FROM desired_value
    THEN RAISE EXCEPTION 'native_job.stale_labels'; END IF;
    IF desired_value='null'::jsonb THEN
      next_calc := next_calc - metadata_key;
    ELSE
      next_calc := pg_catalog.jsonb_set(next_calc,ARRAY[metadata_key],desired_value,true);
    END IF;
  END LOOP;
  -- No parent UPDATE, revision increment, line specification rewrite, or scheduling
  -- call. Unknown JSON keys are retained. An exact retry performs no UPDATE at all.
  IF next_calc IS DISTINCT FROM COALESCE(line.glass_calc,'{}'::jsonb) THEN
    UPDATE public.dg_native_job_lines SET glass_calc=NULLIF(next_calc,'{}'::jsonb)
      WHERE line_id=p_line_id AND internal_job_id=p_internal_job_id;
  END IF;
  RETURN true;
END;
$function$
;
CREATE FUNCTION public.dg_update_native_job(p_internal_job_id uuid, p_expected_revision bigint, p_header jsonb, p_lines jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_job public.dg_native_jobs%ROWTYPE;
  v_sales_order text;
  v_visible_identifier text;
  v_visible_kind text;
  v_now timestamptz := pg_catalog.clock_timestamp();
  v_line jsonb;
  v_line_id uuid;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'native_job.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id=v_actor AND profile.active=true FOR UPDATE)
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id=v_actor AND permission.permission_key='jobs' AND permission.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.permission_required'; END IF;
  IF p_internal_job_id IS NULL OR p_expected_revision IS NULL OR pg_catalog.jsonb_typeof(p_header)<>'object'
    OR pg_catalog.jsonb_typeof(p_lines)<>'array' OR pg_catalog.jsonb_array_length(p_lines)=0
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line)<>'object')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_object_keys(p_header) AS key WHERE key <> ALL(ARRAY[
      'biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson','notes',
      'hinge_color','shop_hours','shop_hours_source','po_numbers','fulfillment_plan','delivery_date',
      'customer_pickup_date','shop_date','shop_date_source']::text[]))
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
      CROSS JOIN LATERAL pg_catalog.jsonb_object_keys(line) AS key WHERE key <> ALL(ARRAY[
        'line_id','line_index','line_status','mode','door_type','config','width','height','custom_slab',
        'custom_slab_width','custom_slab_height','hand','prep','glass','jamb_width','jamb_type','sill',
        'weatherstrip','hinge_type','notes','qty','ro_width','ro_height','material','door_thickness','rip_jamb',
        'glass_calc_status','glass_workorder_detail','vendor_copy_text','glass_warnings','glass_blockers',
        'glass_override','glass_units','glass_calc','sidelight_type','sidelight_glass','transom_glass',
        'sidelight_measurement_left','sidelight_measurement_right','panel_sidelight_width','panel_sidelights',
        'sidelight_specifications','transom_t_bar_size','transom_glass_type_code','transom_custom_glass_description',
        'include_diagram_on_work_order']::text[]))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  SELECT * INTO v_job FROM public.dg_native_jobs AS job
    WHERE job.internal_job_id=p_internal_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'native_job.not_found'; END IF;
  IF v_job.archived_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'native_job.archived'; END IF;
  IF v_job.revision IS DISTINCT FROM p_expected_revision THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.stale_revision';
  END IF;

  v_sales_order := NULLIF(pg_catalog.btrim(p_header->>'biztrack_sales_order'),'');
  IF v_job.origin='legacy_transfer' THEN
    v_visible_identifier:=v_job.visible_identifier; v_visible_kind:=v_job.visible_identifier_kind;
    IF v_job.legacy_identifier_kind='biztrack_sales_order' THEN v_sales_order:=v_job.biztrack_sales_order; END IF;
  ELSIF v_sales_order IS NULL THEN
    v_visible_identifier:=v_job.door_go_reference; v_visible_kind:='door_go_reference';
  ELSE
    v_visible_identifier:=v_sales_order; v_visible_kind:='biztrack_sales_order';
  END IF;
  IF EXISTS (SELECT 1 FROM public.dg_native_jobs AS other WHERE other.internal_job_id<>p_internal_job_id
    AND v_sales_order IS NOT NULL
    AND pg_catalog.lower(pg_catalog.btrim(other.biztrack_sales_order))=pg_catalog.lower(v_sales_order))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_sales_order'; END IF;
  IF pg_catalog.jsonb_typeof(COALESCE(p_header->'po_numbers','[]'::jsonb))<>'array'
    OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value)
      WHERE po.value !~ '^[0-9]+$')
    OR (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)))
      <> (SELECT pg_catalog.count(DISTINCT value) FROM pg_catalog.jsonb_array_elements_text(COALESCE(p_header->'po_numbers','[]'::jsonb)) AS po(value))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE pg_catalog.jsonb_typeof(line)<>'object'
      OR (line ? 'line_id' AND COALESCE(line->>'line_id','') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_warnings','[]'::jsonb))<>'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_blockers','[]'::jsonb))<>'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'glass_units','[]'::jsonb))<>'array'
      OR pg_catalog.jsonb_typeof(COALESCE(line->'panel_sidelights','[]'::jsonb))<>'array'
      OR (line ? 'glass_override' AND line->'glass_override'<>'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_override')<>'object')
      OR (line ? 'glass_calc' AND line->'glass_calc'<>'null'::jsonb AND pg_catalog.jsonb_typeof(line->'glass_calc')<>'object')
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_warnings','[]'::jsonb)) AS warning
        WHERE pg_catalog.jsonb_typeof(warning)<>'object' OR NULLIF(warning->>'code','') IS NULL OR NULLIF(warning->>'message','') IS NULL)
      OR EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(COALESCE(line->'glass_blockers','[]'::jsonb)) AS blocker
        WHERE pg_catalog.jsonb_typeof(blocker)<>'object' OR NULLIF(blocker->>'code','') IS NULL OR NULLIF(blocker->>'message','') IS NULL))
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (
    SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS line
    WHERE NOT public.dg_validate_direct_dimension_glass_source(line)
  ) THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  IF (SELECT pg_catalog.count(*) FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
    <> (SELECT pg_catalog.count(DISTINCT line->>'line_id') FROM pg_catalog.jsonb_array_elements(p_lines) AS line WHERE line ? 'line_id')
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS item
    JOIN public.dg_native_job_lines AS line ON line.line_id=(item->>'line_id')::uuid
    WHERE item ? 'line_id' AND line.internal_job_id<>p_internal_job_id)
  THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;

  UPDATE public.dg_native_jobs AS job SET
    biztrack_sales_order=v_sales_order,visible_identifier=v_visible_identifier,visible_identifier_kind=v_visible_kind,
    lifecycle_stage=COALESCE(p_header->>'lifecycle_stage','Draft'),customer=NULLIF(pg_catalog.btrim(p_header->>'customer'),''),
    site_address=NULLIF(pg_catalog.btrim(p_header->>'site_address'),''),phone=NULLIF(pg_catalog.btrim(p_header->>'phone'),''),
    email=NULLIF(pg_catalog.btrim(p_header->>'email'),''),salesperson=NULLIF(pg_catalog.btrim(p_header->>'salesperson'),''),
    notes=NULLIF(p_header->>'notes',''),hinge_color=NULLIF(pg_catalog.btrim(p_header->>'hinge_color'),''),
    shop_hours=NULLIF(p_header->>'shop_hours','')::numeric,shop_hours_source=NULLIF(p_header->>'shop_hours_source',''),
    po_numbers=COALESCE(p_header->'po_numbers','[]'::jsonb),fulfillment_plan=NULLIF(p_header->>'fulfillment_plan',''),
    delivery_date=NULLIF(p_header->>'delivery_date','')::date,customer_pickup_date=NULLIF(p_header->>'customer_pickup_date','')::date,
    shop_date=NULLIF(p_header->>'shop_date','')::date,shop_date_source=NULLIF(p_header->>'shop_date_source',''),
    revision=job.revision+1,updated_at=v_now,updated_by_user_id=v_actor
  WHERE job.internal_job_id=p_internal_job_id;

  WITH submitted_bound AS (
    SELECT COALESCE(pg_catalog.max((item->>'line_index')::integer),0) AS max_index
    FROM pg_catalog.jsonb_array_elements(p_lines) AS item
  ), aggregate_bound AS (
    SELECT GREATEST(COALESCE(pg_catalog.max(line.line_index),0),submitted_bound.max_index) AS max_index
    FROM public.dg_native_job_lines AS line CROSS JOIN submitted_bound
    WHERE line.internal_job_id=p_internal_job_id
    GROUP BY submitted_bound.max_index
  ), omitted AS (
    SELECT line.line_id,pg_catalog.row_number() OVER (ORDER BY line.line_index,line.line_id) AS archive_ordinal
    FROM public.dg_native_job_lines AS line
    WHERE line.internal_job_id=p_internal_job_id AND line.line_status='Active'
      AND NOT EXISTS (SELECT 1 FROM pg_catalog.jsonb_array_elements(p_lines) AS item
        WHERE item ? 'line_id' AND (item->>'line_id')::uuid=line.line_id)
  )
  UPDATE public.dg_native_job_lines AS line SET
    line_status='Archived',line_index=aggregate_bound.max_index+omitted.archive_ordinal::integer,
    updated_at=v_now,updated_by_user_id=v_actor
  FROM omitted CROSS JOIN aggregate_bound
  WHERE line.line_id=omitted.line_id;

  FOR v_line IN SELECT value FROM pg_catalog.jsonb_array_elements(p_lines) LOOP
    v_line_id:=COALESCE(NULLIF(v_line->>'line_id','')::uuid,extensions.gen_random_uuid());
    IF EXISTS (SELECT 1 FROM public.dg_native_job_lines AS old_line
      WHERE old_line.line_id=v_line_id AND old_line.line_status='Merged')
      AND COALESCE(v_line->>'line_status','Active')<>'Merged'
    THEN RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed'; END IF;
    INSERT INTO public.dg_native_job_lines (
      line_id,internal_job_id,line_index,line_status,mode,door_type,config,width,height,custom_slab,
      custom_slab_width,custom_slab_height,hand,prep,glass,jamb_width,jamb_type,sill,weatherstrip,hinge_type,
      notes,qty,ro_width,ro_height,material,door_thickness,rip_jamb,glass_calc_status,glass_workorder_detail,
      vendor_copy_text,glass_warnings,glass_blockers,glass_override,glass_units,glass_calc,sidelight_type,
      sidelight_glass,transom_glass,sidelight_measurement_left,sidelight_measurement_right,panel_sidelight_width,
      panel_sidelights,sidelight_specifications,transom_t_bar_size,transom_glass_type_code,transom_custom_glass_description,include_diagram_on_work_order,created_at,updated_at,created_by_user_id,updated_by_user_id
    ) VALUES (
      v_line_id,p_internal_job_id,(v_line->>'line_index')::integer,COALESCE(v_line->>'line_status','Active'),v_line->>'mode',
      NULLIF(v_line->>'door_type',''),v_line->>'config',v_line->>'width',v_line->>'height',NULLIF(v_line->>'custom_slab',''),
      NULLIF(v_line->>'custom_slab_width',''),NULLIF(v_line->>'custom_slab_height',''),NULLIF(v_line->>'hand',''),
      NULLIF(v_line->>'prep',''),NULLIF(v_line->>'glass',''),NULLIF(v_line->>'jamb_width',''),NULLIF(v_line->>'jamb_type',''),
      NULLIF(v_line->>'sill',''),NULLIF(v_line->>'weatherstrip',''),NULLIF(v_line->>'hinge_type',''),NULLIF(v_line->>'notes',''),
      COALESCE((v_line->>'qty')::integer,1),NULLIF(v_line->>'ro_width',''),NULLIF(v_line->>'ro_height',''),
      NULLIF(v_line->>'material',''),NULLIF(v_line->>'door_thickness',''),NULLIF(v_line->>'rip_jamb',''),
      NULLIF(v_line->>'glass_calc_status',''),NULLIF(v_line->>'glass_workorder_detail',''),NULLIF(v_line->>'vendor_copy_text',''),
      COALESCE(v_line->'glass_warnings','[]'::jsonb),COALESCE(v_line->'glass_blockers','[]'::jsonb),
      NULLIF(v_line->'glass_override','null'::jsonb),COALESCE(v_line->'glass_units','[]'::jsonb),NULLIF(v_line->'glass_calc','null'::jsonb),
      NULLIF(v_line->>'sidelight_type',''),NULLIF(v_line->>'sidelight_glass',''),NULLIF(v_line->>'transom_glass',''),
      NULLIF(v_line->>'sidelight_measurement_left',''),NULLIF(v_line->>'sidelight_measurement_right',''),
      NULLIF(v_line->>'panel_sidelight_width',''),COALESCE(v_line->'panel_sidelights','[]'::jsonb),COALESCE(NULLIF(v_line->'sidelight_specifications','null'::jsonb),'[]'::jsonb),
      NULLIF(v_line->>'transom_t_bar_size',''),NULLIF(v_line->>'transom_glass_type_code',''),NULLIF(v_line->>'transom_custom_glass_description',''),
      COALESCE((v_line->>'include_diagram_on_work_order')::boolean,true),v_now,v_now,v_actor,v_actor
    ) ON CONFLICT (line_id) DO UPDATE SET
      line_index=EXCLUDED.line_index,line_status=EXCLUDED.line_status,mode=EXCLUDED.mode,door_type=EXCLUDED.door_type,
      config=EXCLUDED.config,width=EXCLUDED.width,height=EXCLUDED.height,custom_slab=EXCLUDED.custom_slab,
      custom_slab_width=EXCLUDED.custom_slab_width,custom_slab_height=EXCLUDED.custom_slab_height,hand=EXCLUDED.hand,
      prep=EXCLUDED.prep,glass=EXCLUDED.glass,jamb_width=EXCLUDED.jamb_width,jamb_type=EXCLUDED.jamb_type,
      sill=EXCLUDED.sill,weatherstrip=EXCLUDED.weatherstrip,hinge_type=EXCLUDED.hinge_type,notes=EXCLUDED.notes,
      qty=EXCLUDED.qty,ro_width=EXCLUDED.ro_width,ro_height=EXCLUDED.ro_height,material=EXCLUDED.material,
      door_thickness=EXCLUDED.door_thickness,rip_jamb=EXCLUDED.rip_jamb,glass_calc_status=EXCLUDED.glass_calc_status,
      glass_workorder_detail=EXCLUDED.glass_workorder_detail,vendor_copy_text=EXCLUDED.vendor_copy_text,
      glass_warnings=EXCLUDED.glass_warnings,glass_blockers=EXCLUDED.glass_blockers,glass_override=EXCLUDED.glass_override,
      glass_units=EXCLUDED.glass_units,glass_calc=NULLIF(
    (COALESCE(EXCLUDED.glass_calc,'{}'::jsonb) - 'labelDoorId' - 'labelProductCode' - 'labelIndividualDoorIds' - 'labelSlabSku')
    || COALESCE((SELECT pg_catalog.jsonb_object_agg(entry.key,entry.value)
      FROM pg_catalog.jsonb_each(COALESCE(dg_native_job_lines.glass_calc,'{}'::jsonb)) AS entry
      WHERE entry.key IN ('labelDoorId','labelProductCode','labelIndividualDoorIds','labelSlabSku')),'{}'::jsonb), '{}'::jsonb),sidelight_type=EXCLUDED.sidelight_type,
      sidelight_glass=EXCLUDED.sidelight_glass,transom_glass=EXCLUDED.transom_glass,
      sidelight_measurement_left=EXCLUDED.sidelight_measurement_left,
      sidelight_measurement_right=EXCLUDED.sidelight_measurement_right,panel_sidelight_width=EXCLUDED.panel_sidelight_width,
      panel_sidelights=EXCLUDED.panel_sidelights,sidelight_specifications=EXCLUDED.sidelight_specifications,
      transom_t_bar_size=EXCLUDED.transom_t_bar_size,transom_glass_type_code=EXCLUDED.transom_glass_type_code,
      transom_custom_glass_description=EXCLUDED.transom_custom_glass_description,include_diagram_on_work_order=EXCLUDED.include_diagram_on_work_order,
      updated_at=EXCLUDED.updated_at,updated_by_user_id=EXCLUDED.updated_by_user_id;
  END LOOP;
  RETURN (SELECT pg_catalog.jsonb_build_object('job',pg_catalog.to_jsonb(job),
    'lines',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(line) ORDER BY line.line_index)
      FROM public.dg_native_job_lines AS line WHERE line.internal_job_id=job.internal_job_id),'[]'::jsonb))
    FROM public.dg_native_jobs AS job WHERE job.internal_job_id=p_internal_job_id);
EXCEPTION
  WHEN unique_violation THEN RAISE EXCEPTION USING MESSAGE = 'native_job.duplicate_identifier';
  WHEN check_violation OR not_null_violation OR invalid_text_representation THEN
    RAISE EXCEPTION USING MESSAGE = 'native_job.validation_failed';
END;
END;
$function$
;
CREATE FUNCTION public.dg_users_record(p_user_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  SELECT jsonb_build_object(
    'userId',p.user_id,'displayName',p.display_name,'companyLocation',p.company_location,
    'active',p.active,'mustChangePassword',p.must_change_password,'passwordChangedAt',p.password_changed_at,
    'permissions',COALESCE(a.grants,'{}'::jsonb))
  FROM public.dg_user_profiles p LEFT JOIN public.dg_permission_assignments a USING (user_id)
  WHERE p.user_id=p_user_id;
$function$
;
CREATE FUNCTION public.dg_users_require_access(p_write boolean)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE actor uuid := auth.uid();
BEGIN
  IF actor IS NULL OR NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles p WHERE p.user_id=actor AND p.active AND NOT p.must_change_password
  ) OR NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=actor AND p.permission_key='users'
      AND (p.access_level='use' OR (p_write IS FALSE AND p.access_level='view'))
  ) THEN RAISE EXCEPTION 'users.permission_required'; END IF;
  RETURN actor;
END $function$
;
CREATE FUNCTION public.dg_users_validate_permissions(p_permissions jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
BEGIN
  IF p_permissions IS NULL OR jsonb_typeof(p_permissions) <> 'object' THEN
    RAISE EXCEPTION 'users.invalid_permissions';
  END IF;
  IF (SELECT count(*) FROM jsonb_object_keys(p_permissions)) <> 6 OR EXISTS (
    SELECT 1 FROM jsonb_each(p_permissions) e
    WHERE e.key NOT IN ('jobs','calendar','production','production_checkpoints','documents','administration')
      OR jsonb_typeof(e.value) <> 'string'
      OR e.value #>> '{}' NOT IN ('none','view','use')
  ) THEN RAISE EXCEPTION 'users.invalid_permissions'; END IF;
  IF (p_permissions->>'jobs' = 'use' AND p_permissions->>'calendar' <> 'use')
    OR (p_permissions->>'jobs' = 'view' AND p_permissions->>'calendar' = 'none')
    OR p_permissions->>'production' <> p_permissions->>'production_checkpoints'
    OR p_permissions->>'production' = 'view'
    OR p_permissions->>'administration' = 'view'
    OR (p_permissions->>'production' = 'use'
        AND (p_permissions->>'jobs' <> 'use' OR p_permissions->>'calendar' <> 'use'))
  THEN RAISE EXCEPTION 'users.incompatible_permissions'; END IF;
END $function$
;
CREATE FUNCTION public.dg_validate_direct_dimension_glass_source(p_line jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
DECLARE
  v_specifications jsonb := COALESCE(NULLIF(p_line->'sidelight_specifications', 'null'::jsonb), '[]'::jsonb);
  v_specification jsonb;
  v_key text;
  v_index numeric;
  v_identity text;
  v_identities text[] := ARRAY[]::text[];
BEGIN
  -- Persistence rejects malformed structure and bounded scalar sources. The shared
  -- application geometry engine remains authoritative for topology and dimensions.
  IF pg_catalog.jsonb_typeof(p_line) <> 'object'
    OR pg_catalog.jsonb_typeof(v_specifications) <> 'array'
  THEN RETURN false; END IF;

  FOR v_specification IN SELECT value FROM pg_catalog.jsonb_array_elements(v_specifications) LOOP
    IF pg_catalog.jsonb_typeof(v_specification) <> 'object' THEN RETURN false; END IF;
    FOR v_key IN SELECT key FROM pg_catalog.jsonb_object_keys(v_specification) AS key LOOP
      IF v_key <> ALL(ARRAY[
        'side','index','finishedWidth','tBarSize','glassTypeCode','customGlassDescription',
        'panelSizeMode','panelConstructionNotes'
      ]::text[]) THEN RETURN false; END IF;
    END LOOP;

    IF NOT (v_specification ? 'side')
      OR pg_catalog.jsonb_typeof(v_specification->'side') <> 'string'
      OR v_specification->>'side' NOT IN ('left','right')
      OR NOT (v_specification ? 'index')
      OR pg_catalog.jsonb_typeof(v_specification->'index') <> 'number'
    THEN RETURN false; END IF;
    v_index := (v_specification->>'index')::numeric;
    IF v_index <> pg_catalog.trunc(v_index) OR v_index < 1 OR v_index > 3 THEN RETURN false; END IF;
    v_identity := (v_specification->>'side') || ':' || v_index::integer::text;
    IF v_identity = ANY(v_identities) THEN RETURN false; END IF;
    v_identities := pg_catalog.array_append(v_identities, v_identity);

    IF v_specification ? 'finishedWidth' AND v_specification->'finishedWidth' <> 'null'::jsonb
      AND (pg_catalog.jsonb_typeof(v_specification->'finishedWidth') IS DISTINCT FROM 'string'
        OR pg_catalog.length(pg_catalog.btrim(v_specification->>'finishedWidth')) NOT BETWEEN 1 AND 32
        OR pg_catalog.btrim(v_specification->>'finishedWidth') !~ '^[0-9[:space:]./''"′’″“”-]+$')
    THEN RETURN false; END IF;
    IF v_specification ? 'tBarSize' AND v_specification->'tBarSize' <> 'null'::jsonb
      AND (pg_catalog.jsonb_typeof(v_specification->'tBarSize') IS DISTINCT FROM 'string'
        OR v_specification->>'tBarSize' NOT IN ('1.5','2.25'))
    THEN RETURN false; END IF;
    IF v_specification ? 'glassTypeCode' AND v_specification->'glassTypeCode' <> 'null'::jsonb
      AND (pg_catalog.jsonb_typeof(v_specification->'glassTypeCode') IS DISTINCT FROM 'string'
        OR v_specification->>'glassTypeCode' NOT IN ('CLEAR','SATIN_ETCH','CUSTOM'))
    THEN RETURN false; END IF;
    IF v_specification ? 'customGlassDescription' AND v_specification->'customGlassDescription' <> 'null'::jsonb
      AND (pg_catalog.jsonb_typeof(v_specification->'customGlassDescription') IS DISTINCT FROM 'string'
        OR pg_catalog.length(v_specification->>'customGlassDescription') > 200)
    THEN RETURN false; END IF;
    IF v_specification->>'glassTypeCode' = 'CUSTOM'
      AND (pg_catalog.jsonb_typeof(v_specification->'customGlassDescription') IS DISTINCT FROM 'string'
        OR pg_catalog.length(pg_catalog.btrim(v_specification->>'customGlassDescription')) NOT BETWEEN 1 AND 200)
    THEN RETURN false; END IF;
    IF v_specification ? 'panelSizeMode' AND v_specification->'panelSizeMode' <> 'null'::jsonb
      AND (pg_catalog.jsonb_typeof(v_specification->'panelSizeMode') IS DISTINCT FROM 'string'
        OR v_specification->>'panelSizeMode' NOT IN ('standard','custom'))
    THEN RETURN false; END IF;
    IF v_specification ? 'panelConstructionNotes' AND v_specification->'panelConstructionNotes' <> 'null'::jsonb
      AND (pg_catalog.jsonb_typeof(v_specification->'panelConstructionNotes') IS DISTINCT FROM 'string'
        OR pg_catalog.length(v_specification->>'panelConstructionNotes') > 1000)
    THEN RETURN false; END IF;
  END LOOP;

  IF p_line ? 'transom_t_bar_size' AND p_line->'transom_t_bar_size' <> 'null'::jsonb
    AND (pg_catalog.jsonb_typeof(p_line->'transom_t_bar_size') IS DISTINCT FROM 'string'
      OR p_line->>'transom_t_bar_size' NOT IN ('1.5','2.25'))
  THEN RETURN false; END IF;
  IF p_line ? 'transom_glass_type_code' AND p_line->'transom_glass_type_code' <> 'null'::jsonb
    AND (pg_catalog.jsonb_typeof(p_line->'transom_glass_type_code') IS DISTINCT FROM 'string'
      OR p_line->>'transom_glass_type_code' NOT IN ('CLEAR','SATIN_ETCH','CUSTOM'))
  THEN RETURN false; END IF;
  IF p_line ? 'transom_custom_glass_description' AND p_line->'transom_custom_glass_description' <> 'null'::jsonb
    AND (pg_catalog.jsonb_typeof(p_line->'transom_custom_glass_description') IS DISTINCT FROM 'string'
      OR pg_catalog.length(p_line->>'transom_custom_glass_description') > 200)
  THEN RETURN false; END IF;
  IF p_line->>'transom_glass_type_code' = 'CUSTOM'
    AND (pg_catalog.jsonb_typeof(p_line->'transom_custom_glass_description') IS DISTINCT FROM 'string'
      OR pg_catalog.length(pg_catalog.btrim(p_line->>'transom_custom_glass_description')) NOT BETWEEN 1 AND 200)
  THEN RETURN false; END IF;
  RETURN true;
END;
$function$
;
CREATE FUNCTION public.enforce_active_fulfillment_order_ownership()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF EXISTS(SELECT 1 FROM public.dg_calendar_items i WHERE i.item_id=NEW.item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL)
    AND EXISTS(SELECT 1 FROM public.dg_calendar_item_orders other JOIN public.dg_calendar_items i ON i.item_id=other.item_id WHERE other.portion_id=NEW.portion_id AND other.item_id<>NEW.item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL)
  THEN RAISE EXCEPTION USING MESSAGE='fulfillment.active_order_owner_exists';END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.enforce_current_fulfillment_portion()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_portion public.dg_fulfillment_order_portions%ROWTYPE;v_primary text;
BEGIN
  IF NEW.current_portion_id IS NULL OR NEW.deleted_at IS NOT NULL OR NEW.completed_at IS NOT NULL THEN RETURN NEW;END IF;
  IF NEW.item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION USING MESSAGE='fulfillment.invalid_request';END IF;
  SELECT * INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.portion_id=NEW.current_portion_id AND p.deleted_at IS NULL;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.unknown_order';END IF;
  SELECT j.biztrack_sales_order INTO v_primary FROM public.dg_native_jobs j WHERE j.internal_job_id=v_portion.linked_internal_job_id;
  IF NEW.sales_order IS DISTINCT FROM v_portion.sales_order OR NEW.order_family_key IS DISTINCT FROM v_portion.family_key THEN RAISE EXCEPTION USING MESSAGE='fulfillment.current_order_mismatch';END IF;
  IF v_portion.sales_order=v_primary AND NEW.linked_internal_job_id IS DISTINCT FROM v_portion.linked_internal_job_id THEN RAISE EXCEPTION USING MESSAGE='fulfillment.primary_job_link_required';END IF;
  IF v_portion.sales_order<>v_primary AND NEW.linked_internal_job_id IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='fulfillment.backorder_job_link_forbidden';END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.ensure_primary_fulfillment_order_membership()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_job public.dg_native_jobs%ROWTYPE;v_family text;v_portion uuid;v_actor uuid:=COALESCE(auth.uid(),NEW.updated_by_user_id);
BEGIN
  IF NEW.linked_internal_job_id IS NULL OR NEW.item_type NOT IN('delivery','customer_pickup') OR NEW.deleted_at IS NOT NULL THEN RETURN NEW;END IF;
  SELECT * INTO v_job FROM public.dg_native_jobs j WHERE j.internal_job_id=NEW.linked_internal_job_id;v_family:=public.dg_sales_order_family(v_job.biztrack_sales_order);IF v_family IS NULL THEN RETURN NEW;END IF;
  SELECT p.portion_id INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.linked_internal_job_id=NEW.linked_internal_job_id AND p.sales_order=v_job.biztrack_sales_order AND p.deleted_at IS NULL FOR UPDATE;
  IF v_portion IS NULL THEN INSERT INTO public.dg_fulfillment_order_portions(linked_internal_job_id,family_key,sales_order,customer_name,salesperson,created_by_user_id)VALUES(NEW.linked_internal_job_id,v_family,v_job.biztrack_sales_order,NEW.customer_name,NEW.salesperson,v_actor)RETURNING portion_id INTO v_portion;
  ELSE UPDATE public.dg_fulfillment_order_portions SET customer_name=NEW.customer_name,salesperson=NEW.salesperson WHERE portion_id=v_portion;END IF;
  INSERT INTO public.dg_calendar_item_orders(item_id,portion_id,attached_by_user_id)VALUES(NEW.item_id,v_portion,v_actor)ON CONFLICT DO NOTHING;
  UPDATE public.dg_calendar_items SET order_family_key=v_family,sales_order=v_job.biztrack_sales_order WHERE item_id=NEW.item_id AND (order_family_key IS DISTINCT FROM v_family OR sales_order IS DISTINCT FROM v_job.biztrack_sales_order);RETURN NEW;
END;$function$
;
CREATE FUNCTION public.load_calendar_staff_away_range(p_start date, p_end_exclusive date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=auth.uid();v_location text;v_admin boolean;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='staff_away.authentication_required';END IF;
  PERFORM public.dg_require_business_access();
  SELECT public.dg_staff_away_legacy_roster_key(COALESCE(NULLIF(pg_catalog.btrim(p.company_location),''),'default')) INTO v_location
  FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true;
  IF v_location IS NULL THEN RAISE EXCEPTION USING MESSAGE='staff_away.active_profile_required';END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions p
    WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level IN ('view','use')
  ) THEN RAISE EXCEPTION USING MESSAGE='staff_away.permission_required';END IF;
  SELECT EXISTS(SELECT 1 FROM public.dg_user_permissions
    WHERE user_id=v_actor AND permission_key='administration' AND access_level='use') INTO v_admin;
  IF p_start IS NULL OR p_end_exclusive IS NULL OR p_end_exclusive<=p_start OR p_end_exclusive-p_start>370 THEN RAISE EXCEPTION USING MESSAGE='staff_away.invalid_range';END IF;
  RETURN pg_catalog.jsonb_build_object(
    'activeStaff',COALESCE((
      SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('staffId',s.staff_id,'displayName',s.display_name,'companyLocation',s.company_location) ORDER BY s.display_name)
      FROM public.dg_capacity_staff s WHERE (v_admin OR s.company_location=v_location) AND s.active
    ),'[]'::jsonb),
    'periods',COALESCE((
      SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
        'periodId',a.period_id,'staffId',a.staff_id,'staffName',s.display_name,
        'companyLocation',a.company_location,'inEditScope',(v_admin OR a.company_location=v_location),'startDate',a.start_date,'endDate',a.end_date,
        'mode',a.away_mode,'partialDragHours',a.partial_drag_hours,'reason',a.reason,'revision',a.revision,
        'createdAt',a.created_at,'updatedAt',a.updated_at,
        'occurrences',(
          SELECT COALESCE(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
            'date',d.day,'deductionHours',CASE WHEN a.away_mode='partial' THEN a.partial_drag_hours ELSE public.dg_staff_away_full_day_impact(a.staff_id,d.day) END
          ) ORDER BY d.day),'[]'::jsonb)
          FROM (SELECT value::date AS day FROM pg_catalog.generate_series(GREATEST(a.start_date,p_start),LEAST(a.end_date,p_end_exclusive-1),'1 day'::interval) value) d
          WHERE public.dg_staff_away_is_working_day(a.company_location,d.day)
        )
      ) ORDER BY a.start_date,s.display_name,a.period_id)
      FROM public.dg_staff_away_periods a JOIN public.dg_capacity_staff s ON s.staff_id=a.staff_id
      WHERE a.deleted_at IS NULL AND a.start_date<p_end_exclusive AND a.end_date>=p_start
    ),'[]'::jsonb)
  );
END $function$
;
CREATE FUNCTION public.load_capacity_exceptions_calendar_range(p_start date, p_end_exclusive date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE location text:=public.dg_calendar_exception_scope();region text;BEGIN IF p_start IS NULL OR p_end_exclusive<=p_start OR p_end_exclusive-p_start>370 THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_range';END IF;SELECT COALESCE(s.region_code,'CA-BC')INTO region FROM public.dg_company_calendar_settings s WHERE s.company_location=location;region:=COALESCE(region,'CA-BC');RETURN pg_catalog.jsonb_build_object('records',COALESCE((SELECT pg_catalog.jsonb_agg(record ORDER BY record->>'startDate',record->>'title')FROM(SELECT pg_catalog.jsonb_build_object('recordId',c.closure_id,'kind','closure','title',c.title,'details',c.details,'startDate',c.start_date,'endDate',c.end_date,'revision',c.revision,'capacityHours',0,'staffNames','[]'::jsonb,'occurrences',(SELECT pg_catalog.jsonb_agg(x::date ORDER BY x)FROM pg_catalog.generate_series(GREATEST(c.start_date,p_start),LEAST(c.end_date,p_end_exclusive-1),'1 day'::interval)x))record FROM public.dg_capacity_closures c WHERE c.company_location=location AND c.deleted_at IS NULL AND c.end_date>=p_start AND c.start_date<p_end_exclusive UNION ALL SELECT pg_catalog.jsonb_build_object('recordId',d.special_day_id,'kind','special_day','title',d.title,'details',d.details,'startDate',d.special_date,'endDate',d.special_date,'revision',d.revision,'capacityHours',COALESCE((SELECT pg_catalog.sum(x.productive_hours)FROM public.dg_special_day_staff x WHERE x.special_day_id=d.special_day_id),0),'staffNames',COALESCE((SELECT pg_catalog.jsonb_agg(s.display_name ORDER BY s.display_name)FROM public.dg_special_day_staff x JOIN public.dg_capacity_staff s ON s.staff_id=x.staff_id WHERE x.special_day_id=d.special_day_id),'[]'::jsonb),'occurrences',pg_catalog.jsonb_build_array(d.special_date))FROM public.dg_special_days d WHERE d.company_location=location AND d.deleted_at IS NULL AND d.special_date>=p_start AND d.special_date<p_end_exclusive UNION ALL SELECT pg_catalog.jsonb_build_object('recordId',h.holiday_key||':'||EXTRACT(YEAR FROM h.holiday_date)::integer,'kind','holiday','title',h.holiday_name,'details',NULL,'startDate',h.holiday_date,'endDate',h.holiday_date,'revision',1,'capacityHours',0,'staffNames','[]'::jsonb,'occurrences',pg_catalog.jsonb_build_array(h.holiday_date))FROM pg_catalog.generate_series(EXTRACT(YEAR FROM p_start)::integer,EXTRACT(YEAR FROM p_end_exclusive-1)::integer)y CROSS JOIN LATERAL public.dg_regional_holiday_candidates(region,y)h LEFT JOIN public.dg_regional_holiday_settings s ON s.company_location=location AND s.holiday_year=y AND s.holiday_key=h.holiday_key WHERE h.holiday_date>=p_start AND h.holiday_date<p_end_exclusive AND COALESCE(s.enabled,true))q),'[]'::jsonb),'exceptionalDates',COALESCE((SELECT pg_catalog.jsonb_agg(d.special_date ORDER BY d.special_date)FROM public.dg_special_days d WHERE d.company_location=location AND d.deleted_at IS NULL AND d.special_date>=p_start AND d.special_date<p_end_exclusive AND EXTRACT(DOW FROM d.special_date)IN(0,6)),'[]'::jsonb));END$function$
;
CREATE FUNCTION public.load_effective_daily_capacity(p_start date, p_end_exclusive date)
 RETURNS SETOF dg_daily_capacity
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  WITH shop AS (
    -- Match the location used by the existing incoming-capacity trigger.
    SELECT COALESCE(NULLIF(pg_catalog.btrim(p.company_location), ''), 'default') AS location
    FROM public.dg_user_profiles p
    WHERE p.active
    ORDER BY p.created_at
    LIMIT 1
  )
  SELECT
    c.production_date,
    CASE WHEN staff.hours IS NOT NULL
      THEN GREATEST(0::numeric, staff.hours - deductions.hours)
      ELSE c.available_hours END AS available_hours,
    COALESCE(staff.hours, c.staff_capacity_hours) AS staff_capacity_hours,
    COALESCE(deductions.hours, c.deduction_hours) AS deduction_hours,
    c.capacity_source, c.is_closed, c.notes, c.details, c.source_system,
    c.calculated_at, c.mirrored_at, c.created_at, c.updated_at
  FROM public.dg_daily_capacity c
  LEFT JOIN shop ON true
  LEFT JOIN LATERAL (
    SELECT pg_catalog.sum(w.productive_hours) FILTER (WHERE v.capacity_role = 'direct_production') AS hours
    FROM public.dg_capacity_staff s
    LEFT JOIN LATERAL (
      SELECT version.capacity_version_id, version.capacity_role
      FROM public.dg_staff_capacity_versions version
      WHERE version.staff_id = s.staff_id AND version.effective_from <= c.production_date
      ORDER BY version.effective_from DESC
      LIMIT 1
    ) v ON true
    LEFT JOIN public.dg_staff_capacity_weekdays w
      ON w.capacity_version_id = v.capacity_version_id
      AND w.weekday = EXTRACT(DOW FROM c.production_date)
    WHERE s.active AND s.company_location = shop.location
    HAVING pg_catalog.count(*) FILTER (WHERE w.capacity_version_id IS NULL) = 0
  ) staff ON c.production_date >= DATE '2026-10-28'
    AND c.source_system = 'apps-script-bridge'
    AND c.capacity_source = 'calculated' AND NOT c.is_closed
    AND public.dg_staff_away_is_working_day(shop.location, c.production_date)
    AND NOT public.dg_capacity_exception_is_closed(shop.location, c.production_date)
    AND public.dg_capacity_override_value(shop.location, c.production_date) IS NULL
    AND public.dg_special_day_capacity(shop.location, c.production_date) IS NULL
  LEFT JOIN LATERAL (
    SELECT CASE
      WHEN c.details->>'native_capacity_layers_applied' = 'true'
        THEN COALESCE((c.details->>'native_capacity_bridge_deduction_hours')::numeric, 0)
      WHEN c.details->>'native_staff_away_applied' = 'true'
        THEN COALESCE((c.details->>'native_staff_away_baseline_deduction_hours')::numeric, 0)
      ELSE COALESCE(c.deduction_hours, 0)
      END + public.dg_staff_away_deduction(shop.location, c.production_date) AS hours
    WHERE staff.hours IS NOT NULL
  ) deductions ON true
  WHERE c.production_date >= p_start AND c.production_date < p_end_exclusive;
$function$
;
CREATE FUNCTION public.load_manager_capacity_configuration()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_location text:=public.dg_settings_scope(false);
BEGIN RETURN pg_catalog.jsonb_build_object('companyLocation',v_location,'staff',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('staffId',s.staff_id,'displayName',s.display_name,'active',s.active,'revision',s.revision,'versions',(SELECT COALESCE(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('effectiveFrom',v.effective_from,'capacityRole',v.capacity_role,'weekdays',(SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('weekday',w.weekday,'scheduledHours',w.scheduled_hours,'capacityHours',COALESCE(w.productive_hours,w.away_impact_hours)) ORDER BY w.weekday)FROM public.dg_staff_capacity_weekdays w WHERE w.capacity_version_id=v.capacity_version_id))ORDER BY v.effective_from DESC),'[]'::jsonb)FROM public.dg_staff_capacity_versions v WHERE v.staff_id=s.staff_id))ORDER BY s.display_name)FROM public.dg_capacity_staff s WHERE s.company_location=v_location),'[]'::jsonb),'workweeks',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('effectiveFrom',v.effective_from,'weekdays',(SELECT pg_catalog.jsonb_agg(w.weekday ORDER BY w.weekday)FROM public.dg_company_workweek_weekdays w WHERE w.workweek_version_id=v.workweek_version_id))ORDER BY v.effective_from DESC)FROM public.dg_company_workweek_versions v WHERE v.company_location=v_location),'[]'::jsonb));END $function$
;
CREATE FUNCTION public.load_manager_capacity_exceptions(p_year integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE location text:=public.dg_settings_scope(false);region text;BEGIN IF p_year NOT BETWEEN 2000 AND 2200 THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_year';END IF;SELECT COALESCE(s.region_code,'CA-BC')INTO region FROM public.dg_company_calendar_settings s WHERE s.company_location=location;region:=COALESCE(region,'CA-BC');RETURN pg_catalog.jsonb_build_object('regionCode',region,'year',p_year,'closures',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('closureId',c.closure_id,'startDate',c.start_date,'endDate',c.end_date,'title',c.title,'details',c.details,'revision',c.revision)ORDER BY c.start_date,c.title)FROM public.dg_capacity_closures c WHERE c.company_location=location AND c.deleted_at IS NULL AND c.end_date>=pg_catalog.make_date(p_year,1,1)AND c.start_date<pg_catalog.make_date(p_year+1,1,1)),'[]'::jsonb),'specialDays',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('specialDayId',d.special_day_id,'date',d.special_date,'title',d.title,'details',d.details,'revision',d.revision,'calculatedCapacity',COALESCE((SELECT pg_catalog.sum(x.productive_hours)FROM public.dg_special_day_staff x WHERE x.special_day_id=d.special_day_id),0),'staff',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('staffId',x.staff_id,'displayName',s.display_name,'scheduledHours',x.scheduled_hours,'productiveHours',x.productive_hours)ORDER BY s.display_name)FROM public.dg_special_day_staff x JOIN public.dg_capacity_staff s ON s.staff_id=x.staff_id WHERE x.special_day_id=d.special_day_id),'[]'::jsonb))ORDER BY d.special_date,d.title)FROM public.dg_special_days d WHERE d.company_location=location AND d.deleted_at IS NULL AND EXTRACT(YEAR FROM d.special_date)=p_year),'[]'::jsonb),'holidays',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('holidayKey',h.holiday_key,'name',h.holiday_name,'date',h.holiday_date,'enabled',COALESCE(s.enabled,true))ORDER BY h.holiday_date)FROM public.dg_regional_holiday_candidates(region,p_year)h LEFT JOIN public.dg_regional_holiday_settings s ON s.company_location=location AND s.holiday_year=p_year AND s.holiday_key=h.holiday_key),'[]'::jsonb),'overrides',COALESCE((SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('date',o.override_date,'overrideCapacity',o.override_capacity,'reason',o.reason,'revision',o.revision,'calculatedCapacity',(c.details->>'native_capacity_bridge_available_hours')::numeric)ORDER BY o.override_date)FROM public.dg_capacity_overrides o LEFT JOIN public.dg_daily_capacity c ON c.production_date=o.override_date WHERE o.company_location=location AND EXTRACT(YEAR FROM o.override_date)=p_year),'[]'::jsonb));END$function$
;
CREATE FUNCTION public.load_staff_away_calendar_range(p_start date, p_end_exclusive date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_location text:=public.dg_staff_away_scope(false);
BEGIN
  IF p_start IS NULL OR p_end_exclusive IS NULL OR p_end_exclusive<=p_start OR p_end_exclusive-p_start>370 THEN RAISE EXCEPTION USING MESSAGE='staff_away.invalid_range';END IF;
  RETURN pg_catalog.jsonb_build_object(
    'activeStaff',COALESCE((
      SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('staffId',s.staff_id,'displayName',s.display_name) ORDER BY s.display_name)
      FROM public.dg_capacity_staff s WHERE s.company_location=v_location AND s.active
    ),'[]'::jsonb),
    'periods',COALESCE((
      SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
        'periodId',a.period_id,'staffId',a.staff_id,'staffName',s.display_name,'startDate',a.start_date,'endDate',a.end_date,
        'mode',a.away_mode,'partialDragHours',a.partial_drag_hours,'reason',a.reason,'revision',a.revision,
        'createdAt',a.created_at,'updatedAt',a.updated_at,
        'occurrences',(
          SELECT COALESCE(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
            'date',d.day,'deductionHours',CASE WHEN a.away_mode='partial' THEN a.partial_drag_hours ELSE public.dg_staff_away_full_day_impact(a.staff_id,d.day) END
          ) ORDER BY d.day),'[]'::jsonb)
          FROM (SELECT value::date AS day FROM pg_catalog.generate_series(GREATEST(a.start_date,p_start),LEAST(a.end_date,p_end_exclusive-1),'1 day'::interval) value) d
          WHERE public.dg_staff_away_is_working_day(v_location,d.day)
        )
      ) ORDER BY a.start_date,s.display_name,a.period_id)
      FROM public.dg_staff_away_periods a JOIN public.dg_capacity_staff s ON s.staff_id=a.staff_id
      WHERE a.company_location=v_location AND a.deleted_at IS NULL AND a.start_date<p_end_exclusive AND a.end_date>=p_start
    ),'[]'::jsonb)
  );
END $function$
;
CREATE FUNCTION public.move_calendar_item(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination_date date, p_closed_acknowledged boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false); v_item public.dg_calendar_items%ROWTYPE; v_order bigint; v_closed boolean:=false; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_item_id IS NULL OR p_expected_revision IS NULL OR p_closed_acknowledged IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_item:'||p_item_id::text,0));
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.not_found'; END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='calendar_item.stale_item'; END IF;
  IF v_item.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.completed_item'; END IF;
  IF v_item.scheduled_date IS NOT DISTINCT FROM p_destination_date THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request'; END IF;
  IF p_destination_date IS NOT NULL THEN SELECT EXISTS(SELECT 1 FROM public.dg_daily_capacity c WHERE c.production_date=p_destination_date AND c.is_closed=true) INTO v_closed; END IF;
  IF v_closed AND NOT p_closed_acknowledged THEN RAISE EXCEPTION USING MESSAGE='calendar_item.closed_date_override_required'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_destination_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM (
    SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_destination_date AND b.deleted_at IS NULL AND b.cancelled_at IS NULL
    UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_destination_date AND i.deleted_at IS NULL AND i.item_id<>p_item_id
  ) x;
  UPDATE public.dg_calendar_items SET scheduled_date=p_destination_date,day_order=v_order,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,destination_was_closed)
  VALUES(p_command_id,p_item_id,CASE WHEN p_destination_date IS NULL THEN 'unschedule' WHEN v_item.scheduled_date IS NULL THEN 'schedule' ELSE 'reschedule' END,
    v_item.scheduled_date,p_destination_date,v_item.day_order,v_order,v_actor,v_now,v_closed);
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'scheduled_date',p_destination_date,'day_order',v_order,'revision',v_item.revision+1);
END; $function$
;
CREATE FUNCTION public.move_fulfillment_order(p_command_id uuid, p_source_item_id uuid, p_sales_order text, p_destination_date date, p_destination_item_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_source public.dg_calendar_items%ROWTYPE;v_destination public.dg_calendar_items%ROWTYPE;v_portion public.dg_fulfillment_order_portions%ROWTYPE;v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();v_new boolean:=false;
BEGIN
  SELECT * INTO v_source FROM public.dg_calendar_items i WHERE i.item_id=p_source_item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL FOR UPDATE;
  SELECT p.* INTO v_portion FROM public.dg_fulfillment_order_portions p JOIN public.dg_calendar_item_orders m ON m.portion_id=p.portion_id WHERE m.item_id=p_source_item_id AND p.sales_order=p_sales_order FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.unknown_order';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_fulfillment_family:'||v_portion.linked_internal_job_id::text||':'||v_portion.family_key,0));
  IF p_destination_item_id IS NOT NULL THEN SELECT * INTO v_destination FROM public.dg_calendar_items i WHERE i.item_id=p_destination_item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL FOR UPDATE;END IF;
  IF v_destination.item_id IS NULL THEN
    SELECT * INTO v_destination FROM public.dg_calendar_items i WHERE i.item_id<>p_source_item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL AND i.order_family_key=v_portion.family_key AND i.item_type=v_source.item_type AND i.scheduled_date IS NOT DISTINCT FROM p_destination_date AND (i.timing IS NULL OR v_source.timing IS NULL OR pg_catalog.lower(i.timing)=pg_catalog.lower(v_source.timing)) ORDER BY i.created_at LIMIT 1 FOR UPDATE;
  END IF;
  IF v_destination.item_id IS NOT NULL AND (v_destination.order_family_key IS DISTINCT FROM v_portion.family_key OR v_destination.item_type IS DISTINCT FROM v_source.item_type OR (v_destination.timing IS NOT NULL AND v_source.timing IS NOT NULL AND pg_catalog.lower(v_destination.timing)<>pg_catalog.lower(v_source.timing))) THEN RAISE EXCEPTION USING MESSAGE='fulfillment.incompatible_trip';END IF;
  IF v_destination.item_id IS NULL THEN
    v_new:=true;v_destination.item_id:=extensions.gen_random_uuid();PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_destination_date::text,'needs_attention'),0));v_order:=public.dg_fulfillment_day_order(p_destination_date,NULL);
    INSERT INTO public.dg_calendar_items(item_id,item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,timing,fulfillment_note,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
    VALUES(v_destination.item_id,v_source.item_type,p_destination_date,NULL,v_source.order_family_key,v_source.customer_name,v_portion.sales_order,v_source.salesperson,v_source.timing,v_source.fulfillment_note,v_order,v_now,v_now,v_actor,v_actor);
  ELSE v_order:=v_destination.day_order;IF v_destination.timing IS NULL AND v_source.timing IS NOT NULL THEN UPDATE public.dg_calendar_items SET timing=v_source.timing,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=v_destination.item_id;END IF;END IF;
  UPDATE public.dg_calendar_item_orders SET item_id=v_destination.item_id,attached_at=v_now,attached_by_user_id=v_actor WHERE item_id=p_source_item_id AND portion_id=v_portion.portion_id;
  UPDATE public.dg_calendar_items SET revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_source_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail)VALUES(p_command_id,v_destination.item_id,CASE WHEN v_new THEN 'split' ELSE 'merge' END,v_source.scheduled_date,COALESCE(v_destination.scheduled_date,p_destination_date),v_source.day_order,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('source_item_id',p_source_item_id,'sales_order',p_sales_order));
  RETURN pg_catalog.jsonb_build_object('source_item_id',p_source_item_id,'destination_item_id',v_destination.item_id,'sales_order',p_sales_order,'destination_date',COALESCE(v_destination.scheduled_date,p_destination_date),'merged',NOT v_new);
END;$function$
;
CREATE FUNCTION public.move_production_booking_to_today(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_wholly_unstarted_acknowledged boolean)
 RETURNS TABLE(move_id uuid, booking_id text, previous_production_date date, new_production_date date, shop_hours numeric, moved_at timestamp with time zone, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_existing public.dg_production_booking_moves%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_destination_was_closed boolean;
  v_move_id uuid := extensions.gen_random_uuid();
  v_moved_at timestamptz := pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS profile WHERE profile.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active OR v_profile.display_name IS NULL
    OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) = 0
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.active_profile_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'production'
      AND permission.access_level = 'use'
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.permission_required'; END IF;
  IF p_command_id IS NULL OR p_booking_id IS NULL OR p_expected_production_date IS NULL
    OR p_wholly_unstarted_acknowledged IS NULL
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.invalid_request'; END IF;
  IF pg_catalog.length(pg_catalog.btrim(p_booking_id)) = 0 OR pg_catalog.length(p_booking_id) > 500
    OR p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.invalid_booking_id'; END IF;
  IF p_wholly_unstarted_acknowledged IS DISTINCT FROM true
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.acknowledgement_required'; END IF;
  IF p_expected_production_date >= v_today
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.not_past_date'; END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_command:' || p_command_id::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_booking_moves AS move WHERE move.command_id = p_command_id;
  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor
      OR v_existing.booking_id IS DISTINCT FROM p_booking_id
      OR v_existing.from_production_date IS DISTINCT FROM p_expected_production_date
      OR v_existing.wholly_unstarted_acknowledged IS DISTINCT FROM true
      OR v_existing.action_type IS DISTINCT FROM 'recovery_to_today'
      OR v_existing.reason IS NOT NULL
      OR v_existing.destination_was_closed IS DISTINCT FROM false
      OR v_existing.closed_date_override_acknowledged IS DISTINCT FROM false
    THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.command_uuid_collision'; END IF;
    RETURN QUERY SELECT v_existing.move_id, v_existing.booking_id, v_existing.from_production_date,
      v_existing.to_production_date, v_existing.shop_hours_snapshot, v_existing.moved_at, 'moved'::text;
    RETURN;
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_booking:' || p_booking_id, 0));
  SELECT EXISTS (
    SELECT 1 FROM public.dg_daily_capacity AS capacity
    WHERE capacity.production_date = v_today AND capacity.is_closed IS TRUE
  ) INTO v_destination_was_closed;
  IF v_destination_was_closed
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.closed_date_override_required'; END IF;

  SELECT * INTO v_booking FROM public.dg_production_bookings AS booking
  WHERE booking.booking_id = p_booking_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.not_found'; END IF;
  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.ineligible_booking'; END IF;
  IF v_current_date = v_today THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.already_moved'; END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.stale_booking'; END IF;
  IF v_current_date > v_today OR v_booking.booking_kind IS DISTINCT FROM 'production'
    OR v_booking.deleted_at IS NOT NULL OR v_booking.cancelled_at IS NOT NULL
    OR v_booking.status IS DISTINCT FROM 'active' OR v_booking.schedule_status IS DISTINCT FROM 'confirmed'
    OR v_booking.board_visible IS NOT DISTINCT FROM false OR v_booking.locked IS NOT DISTINCT FROM true
    OR pg_catalog.length(pg_catalog.btrim(v_booking.booking_id)) = 0 OR v_booking.shop_hours IS NULL
    OR v_booking.shop_hours < 0 OR v_booking.shop_hours > 99999999.99
    OR v_booking.shop_hours <> pg_catalog.trunc(v_booking.shop_hours, 2) OR v_booking.completed_at IS NOT NULL
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_move.ineligible_booking'; END IF;

  UPDATE public.dg_production_bookings AS booking
  SET production_date = pg_catalog.to_char(v_today, 'YYYY-MM-DD'), updated_at = v_moved_at
  WHERE booking.booking_id = p_booking_id;
  INSERT INTO public.dg_production_booking_moves (
    move_id, command_id, booking_id, from_production_date, to_production_date,
    shop_hours_snapshot, actor_user_id, actor_display_name_snapshot, moved_at,
    original_updated_at_snapshot, wholly_unstarted_acknowledged, source_system, created_at,
    action_type, reason, destination_was_closed, closed_date_override_acknowledged
  ) VALUES (
    v_move_id, p_command_id, p_booking_id, v_current_date, v_today,
    v_booking.shop_hours::numeric(10,2), v_actor, pg_catalog.btrim(v_profile.display_name), v_moved_at,
    v_booking.updated_at, true, 'doorgo_native', v_moved_at,
    'recovery_to_today', NULL, false, false
  );
  RETURN QUERY SELECT v_move_id, p_booking_id, v_current_date, v_today,
    v_booking.shop_hours::numeric(10,2), v_moved_at, 'moved'::text;
END;
END;
$function$
;
CREATE FUNCTION public.parse_production_booking_date(p_value text)
 RETURNS date
 LANGUAGE plpgsql
 IMMUTABLE STRICT
 SET search_path TO ''
AS $function$
DECLARE
  v_date date;
BEGIN
  IF p_value !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN
    RETURN NULL;
  END IF;

  BEGIN
    v_date := p_value::date;
  EXCEPTION
    WHEN invalid_datetime_format OR datetime_field_overflow THEN
      RETURN NULL;
  END;

  IF pg_catalog.to_char(v_date, 'YYYY-MM-DD') IS DISTINCT FROM p_value THEN
    RETURN NULL;
  END IF;

  RETURN v_date;
END;
$function$
;
CREATE FUNCTION public.place_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean)
 RETURNS TABLE(move_id uuid, booking_id text, previous_production_date date, new_production_date date, previous_day_order bigint, new_day_order bigint, shop_hours numeric, moved_at timestamp with time zone, action_type text, destination_was_closed boolean, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid();v_profile public.dg_user_profiles%ROWTYPE;v_booking public.dg_production_bookings%ROWTYPE;v_native public.dg_native_jobs%ROWTYPE;
  v_current date;v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();v_move_id uuid:=extensions.gen_random_uuid();v_closed boolean:=false;v_action text;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_placement.authentication_required';END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles p WHERE p.user_id=v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE='production_placement.active_profile_required';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='production' AND p.access_level='use') OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level='use') THEN RAISE EXCEPTION USING MESSAGE='production_placement.permission_required';END IF;
  IF p_command_id IS NULL OR p_booking_id IS NULL OR p_expected_production_date IS NOT DISTINCT FROM p_destination_production_date OR NULLIF(pg_catalog.btrim(p_backdate_reason),'') IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='production_placement.invalid_request';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_command:'||p_command_id::text,0));
  IF EXISTS(SELECT 1 FROM public.dg_production_booking_moves m WHERE m.command_id=p_command_id)THEN RAISE EXCEPTION USING MESSAGE='production_placement.command_uuid_collision';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_booking:'||p_booking_id,0));
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.booking_id=p_booking_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='production_placement.not_found';END IF;
  v_current:=public.parse_production_booking_date(v_booking.production_date);
  IF v_current IS DISTINCT FROM p_expected_production_date THEN RAISE EXCEPTION USING MESSAGE='production_placement.stale_booking';END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production' OR v_booking.deleted_at IS NOT NULL OR v_booking.cancelled_at IS NOT NULL OR v_booking.status IS DISTINCT FROM 'active' OR v_booking.schedule_status IS DISTINCT FROM 'confirmed' OR v_booking.board_visible IS NOT DISTINCT FROM false OR v_booking.locked IS NOT DISTINCT FROM true OR v_booking.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='production_placement.ineligible_booking';END IF;
  SELECT * INTO v_native FROM public.dg_native_jobs j WHERE j.visible_identifier=v_booking.job_id AND j.archived_at IS NULL FOR UPDATE;
  IF FOUND AND NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='jobs' AND p.access_level='use')THEN RAISE EXCEPTION USING MESSAGE='production_placement.jobs_permission_required';END IF;
  IF p_destination_production_date IS NOT NULL THEN SELECT EXISTS(SELECT 1 FROM public.dg_daily_capacity c WHERE c.production_date=p_destination_production_date AND c.is_closed=true) INTO v_closed;IF v_closed AND p_closed_date_override_acknowledged IS DISTINCT FROM true THEN RAISE EXCEPTION USING MESSAGE='production_placement.closed_date_override_required';END IF;END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_destination_production_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_destination_production_date AND b.booking_id<>p_booking_id AND b.deleted_at IS NULL AND b.cancelled_at IS NULL UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_destination_production_date AND i.deleted_at IS NULL)x;
  UPDATE public.dg_production_bookings SET production_date=CASE WHEN p_destination_production_date IS NULL THEN NULL ELSE p_destination_production_date::text END,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE dg_production_bookings.booking_id=p_booking_id;
  IF v_native.internal_job_id IS NOT NULL THEN UPDATE public.dg_native_jobs SET shop_date=p_destination_production_date,shop_date_source=CASE WHEN p_destination_production_date IS NULL THEN NULL ELSE 'Manual' END,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE internal_job_id=v_native.internal_job_id;END IF;
  v_action:=CASE WHEN p_destination_production_date IS NULL THEN 'unschedule' WHEN v_current IS NULL THEN 'schedule' ELSE 'reschedule' END;
  INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
  VALUES(v_move_id,p_command_id,p_booking_id,v_current,p_destination_production_date,v_booking.shop_hours,v_actor,pg_catalog.btrim(v_profile.display_name),v_now,v_booking.updated_at,true,'doorgo_native',v_now,v_action,NULL,v_closed,v_closed);
  RETURN QUERY SELECT v_move_id,p_booking_id,v_current,p_destination_production_date,v_booking.day_order,v_order,v_booking.shop_hours::numeric(10,2),v_now,v_action,v_closed,'moved'::text;
END;
END;
$function$
;
CREATE FUNCTION public.prevent_duplicate_linked_fulfillment_item()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF NEW.linked_internal_job_id IS NULL OR NEW.item_type NOT IN('delivery','customer_pickup') OR NEW.deleted_at IS NOT NULL OR NEW.completed_at IS NOT NULL THEN RETURN NEW;END IF;
  IF EXISTS(
    SELECT 1 FROM public.dg_calendar_items i
    WHERE i.linked_internal_job_id=NEW.linked_internal_job_id AND i.item_type=NEW.item_type AND i.deleted_at IS NULL AND i.completed_at IS NULL AND i.item_id<>NEW.item_id
  ) OR EXISTS(
    SELECT 1 FROM public.dg_fulfillment_order_portions p JOIN public.dg_calendar_item_orders m ON m.portion_id=p.portion_id JOIN public.dg_calendar_items i ON i.item_id=m.item_id
    JOIN public.dg_native_jobs j ON j.internal_job_id=p.linked_internal_job_id
    WHERE p.linked_internal_job_id=NEW.linked_internal_job_id AND p.sales_order=j.biztrack_sales_order AND i.item_type=NEW.item_type AND i.deleted_at IS NULL AND i.completed_at IS NULL AND i.item_id<>NEW.item_id
  ) THEN RAISE EXCEPTION USING MESSAGE='calendar_item.duplicate_fulfillment';END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.preview_google_production_reconciliation(p_events jsonb)
 RETURNS TABLE(classification text, calendar_id text, calendar_event_id text, google_production_date date, google_title text, google_shop_hours numeric, google_salesperson text, google_sales_order text, booking_id text, job_id text, stored_production_date date, stored_title text, stored_shop_hours numeric, stored_salesperson text, stored_status text, stored_schedule_status text, stored_completed_at timestamp with time zone, detail jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%rowtype;
begin

  if v_actor is null then
    raise exception using
      message = 'production_reconciliation.authentication_required';
  end if;

  select *
  into v_profile
  from public.dg_user_profiles as profile
  where profile.user_id = v_actor;

  if not found
    or not v_profile.active
  then
    raise exception using
      message = 'production_reconciliation.active_profile_required';
  end if;

  if not exists (
    select 1
    from public.dg_user_permissions as permission
    where permission.user_id = v_actor
      and permission.permission_key = 'production'
      and permission.access_level in ('view','use')
  ) then
    raise exception using
      message = 'production_reconciliation.permission_required';
  end if;

  if p_events is null
    or jsonb_typeof(p_events) <> 'array'
  then
    raise exception using
      message = 'production_reconciliation.invalid_payload';
  end if;

  return query

  with incoming as (
    select
      row_number() over () as input_row_number,

      nullif(btrim(e.calendar_id), '') as calendar_id,
      nullif(btrim(e.calendar_event_id), '') as calendar_event_id,

      public.parse_production_booking_date(e.production_date)
        as production_date,

      nullif(btrim(e.title), '') as title,
      e.shop_hours,

      nullif(btrim(e.salesperson), '') as salesperson,
      nullif(btrim(e.sales_order), '') as sales_order

    from jsonb_to_recordset(p_events) as e(
      calendar_id text,
      calendar_event_id text,
      production_date text,
      title text,
      shop_hours numeric,
      salesperson text,
      sales_order text
    )
  ),

  identity_counts as (
    select
      i.calendar_id,
      i.calendar_event_id,
      count(*) as identity_count

    from incoming as i

    where i.calendar_id is not null
      and i.calendar_event_id is not null

    group by
      i.calendar_id,
      i.calendar_event_id
  ),

  validated as (
    select
      i.*,
      coalesce(ic.identity_count, 0) as identity_count,

      case
        when i.calendar_id is null
          then 'MISSING_CALENDAR_ID'

        when i.calendar_event_id is null
          then 'MISSING_CALENDAR_EVENT_ID'

        when coalesce(ic.identity_count, 0) > 1
          then 'DUPLICATE_INPUT_IDENTITY'

        when i.production_date is null
          then 'INVALID_PRODUCTION_DATE'

        when i.title is null
          then 'MISSING_TITLE'

        when i.shop_hours is not null
          and (
            i.shop_hours < 0
            or i.shop_hours > 99999999.99
            or i.shop_hours <> trunc(i.shop_hours, 2)
          )
          then 'INVALID_SHOP_HOURS'

        else null
      end as input_problem

    from incoming as i

    left join identity_counts as ic
      on ic.calendar_id = i.calendar_id
     and ic.calendar_event_id = i.calendar_event_id
  ),

  compared as (
    select
      v.*,

      b.booking_id,
      b.job_id,

      public.parse_production_booking_date(b.production_date)
        as stored_production_date,

      b.title as stored_title,
      b.shop_hours as stored_shop_hours,
      b.salesperson as stored_salesperson,
      b.status as stored_status,
      b.schedule_status as stored_schedule_status,
      b.completed_at as stored_completed_at,

      case
        when v.input_problem is not null
          then 'MANUAL_REVIEW'

        when b.booking_id is null
          then 'NEW'

        when
          public.parse_production_booking_date(b.production_date)
            is distinct from v.production_date
          and (
            b.title is distinct from v.title
            or b.shop_hours is distinct from v.shop_hours
            or b.salesperson is distinct from v.salesperson
          )
          then 'MOVED_AND_CHANGED'

        when
          public.parse_production_booking_date(b.production_date)
            is distinct from v.production_date
          then 'MOVED'

        when
          b.title is distinct from v.title
          or b.shop_hours is distinct from v.shop_hours
          or b.salesperson is distinct from v.salesperson
          then 'CHANGED'

        else 'MATCH'
      end as reconciliation_classification

    from validated as v

    left join public.dg_production_bookings as b
      on b.calendar_id = v.calendar_id
     and b.calendar_event_id = v.calendar_event_id
  )

  select
    c.reconciliation_classification,
    c.calendar_id,
    c.calendar_event_id,
    c.production_date,
    c.title,
    c.shop_hours,
    c.salesperson,
    c.sales_order,
    c.booking_id,
    c.job_id,
    c.stored_production_date,
    c.stored_title,
    c.stored_shop_hours,
    c.stored_salesperson,
    c.stored_status,
    c.stored_schedule_status,
    c.stored_completed_at,

    jsonb_build_object(
      'input_problem', c.input_problem,
      'input_identity_count', c.identity_count,

      'date_changed',
        c.booking_id is not null
        and c.stored_production_date
          is distinct from c.production_date,

      'title_changed',
        c.booking_id is not null
        and c.stored_title
          is distinct from c.title,

      'hours_changed',
        c.booking_id is not null
        and c.stored_shop_hours
          is distinct from c.shop_hours,

      'salesperson_changed',
        c.booking_id is not null
        and c.stored_salesperson
          is distinct from c.salesperson,

      'sales_order', c.sales_order
    )

  from compared as c

  order by
    c.production_date nulls last,
    c.salesperson nulls last,
    c.title nulls last,
    c.calendar_event_id,
    c.input_row_number;

end;
$function$
;
CREATE FUNCTION public.preview_missing_google_production_bookings(p_events jsonb, p_start_date date, p_end_date date)
 RETURNS TABLE(classification text, booking_id text, job_id text, calendar_id text, calendar_event_id text, production_date date, title text, shop_hours numeric, salesperson text, status text, schedule_status text, completed_at timestamp with time zone, source text, source_system text, detail jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%rowtype;
begin

  if v_actor is null then
    raise exception using
      message = 'production_reconciliation.authentication_required';
  end if;

  select *
  into v_profile
  from public.dg_user_profiles as profile
  where profile.user_id = v_actor;

  if not found
    or not v_profile.active
  then
    raise exception using
      message = 'production_reconciliation.active_profile_required';
  end if;

  if not exists (
    select 1
    from public.dg_user_permissions as permission
    where permission.user_id = v_actor
      and permission.permission_key = 'production'
      and permission.access_level in ('view','use')
  ) then
    raise exception using
      message = 'production_reconciliation.permission_required';
  end if;

  if p_events is null
    or jsonb_typeof(p_events) <> 'array'
    or p_start_date is null
    or p_end_date is null
    or p_start_date > p_end_date
    or p_end_date - p_start_date > 366
  then
    raise exception using
      message = 'production_reconciliation.invalid_payload';
  end if;

  return query

  with incoming as (
    select
      nullif(btrim(e.calendar_id), '') as incoming_calendar_id,
      nullif(btrim(e.calendar_event_id), '') as incoming_calendar_event_id
    from jsonb_to_recordset(p_events) as e(
      calendar_id text,
      calendar_event_id text,
      production_date text,
      title text,
      shop_hours numeric,
      salesperson text,
      sales_order text
    )
  ),

  candidate_bookings as (
    select
      b.booking_id,
      b.job_id,
      b.calendar_id,
      b.calendar_event_id,
      public.parse_production_booking_date(b.production_date)
        as production_date,
      b.title,
      b.shop_hours,
      b.salesperson,
      b.status,
      b.schedule_status,
      b.completed_at,
      b.source,
      b.source_system
    from public.dg_production_bookings as b
    where b.booking_kind = 'production'
      and b.deleted_at is null
      and b.cancelled_at is null
      and b.calendar_id is not null
      and btrim(b.calendar_id) <> ''
      and b.calendar_event_id is not null
      and btrim(b.calendar_event_id) <> ''
      and public.parse_production_booking_date(b.production_date)
            between p_start_date and p_end_date
  )

  select
    'MISSING_FROM_GOOGLE'::text,
    b.booking_id,
    b.job_id,
    b.calendar_id,
    b.calendar_event_id,
    b.production_date,
    b.title,
    b.shop_hours,
    b.salesperson,
    b.status,
    b.schedule_status,
    b.completed_at,
    b.source,
    b.source_system,

    jsonb_build_object(
      'review_required', true,
      'automatic_delete_allowed', false,
      'reason',
        'DoorGo production booking identity absent from supplied Google snapshot'
    )

  from candidate_bookings as b

  where not exists (
    select 1
    from incoming as i
    where i.incoming_calendar_id = b.calendar_id
      and i.incoming_calendar_event_id = b.calendar_event_id
  )

  order by
    b.production_date,
    b.salesperson,
    b.title,
    b.booking_id;

end;
$function$
;
CREATE FUNCTION public.preview_new_google_production_events(p_events jsonb)
 RETURNS TABLE(classification text, calendar_id text, calendar_event_id text, production_date date, title text, shop_hours numeric, salesperson text, sales_order text, resolved_job_id text, detail jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%rowtype;
begin

  if v_actor is null then
    raise exception using
      message = 'production_reconciliation.authentication_required';
  end if;

  select *
  into v_profile
  from public.dg_user_profiles as profile
  where profile.user_id = v_actor;

  if not found or not v_profile.active then
    raise exception using
      message = 'production_reconciliation.active_profile_required';
  end if;

  if not exists (
    select 1
    from public.dg_user_permissions as permission
    where permission.user_id = v_actor
      and permission.permission_key = 'production'
      and permission.access_level in ('view', 'use')
  ) then
    raise exception using
      message = 'production_reconciliation.permission_required';
  end if;

  if p_events is null
    or jsonb_typeof(p_events) <> 'array'
  then
    raise exception using
      message = 'production_reconciliation.invalid_payload';
  end if;

  return query

  with incoming as (
    select
      row_number() over () as input_row_number,

      nullif(btrim(e.calendar_id), '') as incoming_calendar_id,
      nullif(btrim(e.calendar_event_id), '') as incoming_calendar_event_id,

      public.parse_production_booking_date(e.production_date)
        as incoming_production_date,

      nullif(btrim(e.title), '') as incoming_title,
      e.shop_hours as incoming_shop_hours,
      nullif(btrim(e.salesperson), '') as incoming_salesperson,
      nullif(btrim(e.sales_order), '') as incoming_sales_order

    from jsonb_to_recordset(p_events) as e(
      calendar_id text,
      calendar_event_id text,
      production_date text,
      title text,
      shop_hours numeric,
      salesperson text,
      sales_order text
    )
  ),

  identity_counts as (
    select
      i.incoming_calendar_id,
      i.incoming_calendar_event_id,
      count(*) as identity_count
    from incoming as i
    where i.incoming_calendar_id is not null
      and i.incoming_calendar_event_id is not null
    group by
      i.incoming_calendar_id,
      i.incoming_calendar_event_id
  ),

  analyzed as (
    select
      i.*,

      coalesce(ic.identity_count, 0) as identity_count,

      (
        select count(*)
        from public.dg_jobs j
        where (
          case
            when btrim(j.job_id) ~ '^[0-9]+$'
              then btrim(j.job_id)

            when btrim(j.job_id)
                   ~* '^SO#[[:space:]]*[0-9]+$'
              then regexp_replace(
                btrim(j.job_id),
                '^SO#[[:space:]]*',
                '',
                'i'
              )

            else null
          end
        ) = i.incoming_sales_order
      ) as all_job_matches,

      (
        select count(*)
        from public.dg_jobs j
        where (
          case
            when btrim(j.job_id) ~ '^[0-9]+$'
              then btrim(j.job_id)

            when btrim(j.job_id)
                   ~* '^SO#[[:space:]]*[0-9]+$'
              then regexp_replace(
                btrim(j.job_id),
                '^SO#[[:space:]]*',
                '',
                'i'
              )

            else null
          end
        ) = i.incoming_sales_order
          and j.active = 'Yes'
          and j.status is null
      ) as eligible_job_matches,

      (
        select j.job_id
        from public.dg_jobs j
        where (
          case
            when btrim(j.job_id) ~ '^[0-9]+$'
              then btrim(j.job_id)

            when btrim(j.job_id)
                   ~* '^SO#[[:space:]]*[0-9]+$'
              then regexp_replace(
                btrim(j.job_id),
                '^SO#[[:space:]]*',
                '',
                'i'
              )

            else null
          end
        ) = i.incoming_sales_order
          and j.active = 'Yes'
          and j.status is null
        order by j.job_id
        limit 1
      ) as matched_job_id,

      exists (
        select 1
        from public.dg_production_bookings b
        where b.calendar_id = i.incoming_calendar_id
          and b.calendar_event_id =
                i.incoming_calendar_event_id
      ) as calendar_identity_exists,

      exists (
        select 1
        from public.dg_production_bookings b
        where b.booking_kind = 'production'
          and b.cancelled_at is null
          and b.deleted_at is null
          and (
            case
              when btrim(coalesce(b.job_id, ''))
                     ~ '^[0-9]+$'
                then btrim(b.job_id)

              when btrim(coalesce(b.job_id, ''))
                     ~* '^SO#[[:space:]]*[0-9]+$'
                then regexp_replace(
                  btrim(b.job_id),
                  '^SO#[[:space:]]*',
                  '',
                  'i'
                )

              else
                nullif(
                  btrim(
                    coalesce(
                      b.raw_booking ->> 'google_sales_order',
                      b.raw_booking ->> 'salesOrder',
                      b.raw_booking ->> 'cutover_google_sales_order'
                    )
                  ),
                  ''
                )
            end
          ) = i.incoming_sales_order
      ) as existing_production_for_sales_order

    from incoming i
    left join identity_counts ic
      on ic.incoming_calendar_id = i.incoming_calendar_id
     and ic.incoming_calendar_event_id =
           i.incoming_calendar_event_id
  )

  select
    case
      when a.incoming_calendar_id is null
        or a.incoming_calendar_event_id is null
        or a.incoming_production_date is null
        or a.incoming_title is null
        or a.incoming_salesperson is null
        or a.incoming_shop_hours is null
        or a.incoming_shop_hours < 0
        or a.incoming_shop_hours > 99999999.99
        or a.incoming_shop_hours <>
             trunc(a.incoming_shop_hours, 2)
      then 'MANUAL_REVIEW'

      when a.identity_count > 1
      then 'MANUAL_REVIEW'

      when a.calendar_identity_exists
      then 'ALREADY_EXISTS'

      when a.incoming_sales_order is null
        or a.incoming_sales_order !~ '^[0-9]+$'
      then 'MANUAL_REVIEW'

      when a.existing_production_for_sales_order
      then 'MANUAL_REVIEW'

      when a.eligible_job_matches = 1
      then 'NEW_LINKED_JOB'

      when a.all_job_matches > 0
        and a.eligible_job_matches = 0
      then 'MANUAL_REVIEW'

      when a.eligible_job_matches > 1
      then 'MANUAL_REVIEW'

      else 'NEW_BIZTRACK_ONLY'
    end as classification,

    a.incoming_calendar_id,
    a.incoming_calendar_event_id,
    a.incoming_production_date,
    a.incoming_title,
    a.incoming_shop_hours,
    a.incoming_salesperson,
    a.incoming_sales_order,

    case
      when a.eligible_job_matches = 1
      then a.matched_job_id
      else null
    end,

    jsonb_build_object(
      'input_identity_count', a.identity_count,
      'calendar_identity_exists',
        a.calendar_identity_exists,
      'all_dg_job_matches', a.all_job_matches,
      'eligible_dg_job_matches',
        a.eligible_job_matches,
      'existing_production_for_sales_order',
        a.existing_production_for_sales_order,
      'resolved_job_id',
        case
          when a.eligible_job_matches = 1
          then a.matched_job_id
          else null
        end
    )

  from analyzed a

  order by
    a.incoming_production_date nulls last,
    a.incoming_salesperson nulls last,
    a.incoming_title nulls last,
    a.input_row_number;

end;
$function$
;
CREATE FUNCTION public.read_production_flow_checkpoint_day(p_production_date date)
 RETURNS TABLE(checkpoint_id uuid, production_date date, revision_number integer, status text, calculated_opening_carry_hours numeric, actual_opening_carry_hours numeric, adjustment_hours numeric, note text, removal_reason text, recorded_at timestamp with time zone, recorded_by_display_name text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND OR NOT v_profile.active THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM public.dg_user_permissions AS permission
      WHERE permission.user_id = v_actor
        AND permission.permission_key = 'production_checkpoints'
        AND permission.access_level IN ('view', 'use')
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.permission_required';
  END IF;

  IF p_production_date IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.invalid_date';
  END IF;

  IF p_production_date > v_today THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.future_date_not_allowed';
  END IF;

  RETURN QUERY
  SELECT
    checkpoint.checkpoint_id,
    checkpoint.production_date,
    checkpoint.revision_number,
    CASE
      WHEN checkpoint.confirmed_at IS NULL THEN 'removed'
      WHEN checkpoint.checkpoint_status = 'confirmed' THEN 'confirmed'
      ELSE 'revised'
    END,
    checkpoint.calculated_opening_carry_snapshot,
    checkpoint.opening_carry_hours,
    checkpoint.adjustment_hours_snapshot,
    CASE WHEN checkpoint.confirmed_at IS NOT NULL THEN checkpoint.note ELSE NULL END,
    CASE WHEN checkpoint.confirmed_at IS NULL THEN checkpoint.note ELSE NULL END,
    checkpoint.recorded_at,
    recorder.display_name
  FROM public.dg_production_flow_checkpoints AS checkpoint
  LEFT JOIN public.dg_user_profiles AS recorder
    ON recorder.user_id = checkpoint.recorded_by_user_id
  WHERE checkpoint.production_date = p_production_date
  ORDER BY checkpoint.revision_number DESC;
END;
END;
$function$
;
CREATE FUNCTION public.read_recent_production_flow_checkpoint_history(p_limit integer)
 RETURNS TABLE(checkpoint_id uuid, production_date date, revision_number integer, status text, calculated_opening_carry_hours numeric, actual_opening_carry_hours numeric, adjustment_hours numeric, note text, removal_reason text, recorded_at timestamp with time zone, recorded_by_display_name text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND OR NOT v_profile.active THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM public.dg_user_permissions AS permission
      WHERE permission.user_id = v_actor
        AND permission.permission_key = 'production_checkpoints'
        AND permission.access_level IN ('view', 'use')
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.permission_required';
  END IF;

  IF p_limit IS NULL OR p_limit < 1 OR p_limit > 50 THEN
    RAISE EXCEPTION USING MESSAGE = 'checkpoint_read.invalid_limit';
  END IF;

  RETURN QUERY
  SELECT
    checkpoint.checkpoint_id,
    checkpoint.production_date,
    checkpoint.revision_number,
    CASE
      WHEN checkpoint.confirmed_at IS NULL THEN 'removed'
      WHEN checkpoint.checkpoint_status = 'confirmed' THEN 'confirmed'
      ELSE 'revised'
    END,
    checkpoint.calculated_opening_carry_snapshot,
    checkpoint.opening_carry_hours,
    checkpoint.adjustment_hours_snapshot,
    CASE WHEN checkpoint.confirmed_at IS NOT NULL THEN checkpoint.note ELSE NULL END,
    CASE WHEN checkpoint.confirmed_at IS NULL THEN checkpoint.note ELSE NULL END,
    checkpoint.recorded_at,
    recorder.display_name
  FROM public.dg_production_flow_checkpoints AS checkpoint
  LEFT JOIN public.dg_user_profiles AS recorder
    ON recorder.user_id = checkpoint.recorded_by_user_id
  WHERE checkpoint.production_date <= v_today
  ORDER BY checkpoint.production_date DESC, checkpoint.revision_number DESC
  LIMIT p_limit;
END;
END;
$function$
;
CREATE FUNCTION public.read_recent_production_recovery_bookings(p_start_date date, p_end_date date, p_limit integer)
 RETURNS TABLE(booking_id text, production_date date, shop_hours numeric, display_title text, job_id text, sales_order text, booking_kind text, schedule_status text, booking_origin text, explicitly_completed boolean, locked boolean, legacy_calendar_linked boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_read.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND OR NOT v_profile.active THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_read.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'production'
      AND permission.access_level IN ('view', 'use')
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_read.permission_required';
  END IF;

  IF p_start_date IS NULL OR p_end_date IS NULL OR p_limit IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_read.invalid_request';
  END IF;

  IF p_start_date > p_end_date
    OR p_end_date >= v_today
    OR p_end_date - p_start_date > 93
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_read.invalid_date_range';
  END IF;

  IF p_limit < 1 OR p_limit > 100 THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_read.invalid_limit';
  END IF;

  RETURN QUERY
  SELECT
    booking.booking_id,
    parsed.production_date,
    booking.shop_hours::numeric(10,2),
    COALESCE(
      NULLIF(pg_catalog.btrim(booking.title), ''),
      booking.booking_id
    ),
    booking.job_id,
    NULLIF(pg_catalog.btrim(booking.raw_booking ->> 'salesOrder'), ''),
    booking.booking_kind,
    booking.schedule_status,
    booking.source_system,
    false,
    COALESCE(booking.locked, false),
    booking.calendar_id IS NOT NULL OR booking.calendar_event_id IS NOT NULL
  FROM public.dg_production_bookings AS booking
  CROSS JOIN LATERAL (
    SELECT public.parse_production_booking_date(booking.production_date)
      AS production_date
  ) AS parsed
  WHERE parsed.production_date IS NOT NULL
    AND parsed.production_date BETWEEN p_start_date AND p_end_date
    AND parsed.production_date < v_today
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL
    AND booking.cancelled_at IS NULL
    AND booking.status = 'active'
    AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false
    AND booking.locked IS DISTINCT FROM true
    AND pg_catalog.length(pg_catalog.btrim(booking.booking_id)) > 0
    AND booking.shop_hours IS NOT NULL
    AND booking.shop_hours >= 0
    AND booking.shop_hours <= 99999999.99
    AND booking.shop_hours = pg_catalog.trunc(booking.shop_hours, 2)
    AND booking.completed_at IS NULL
  ORDER BY
    parsed.production_date DESC,
    COALESCE(NULLIF(pg_catalog.btrim(booking.title), ''), booking.booking_id),
    booking.booking_id
  LIMIT p_limit;
END;
END;
$function$
;
CREATE FUNCTION public.record_production_reconciliation_run(p_run_type text, p_window_start date, p_window_end date, p_summary jsonb, p_metadata jsonb DEFAULT '{}'::jsonb, p_idempotency_key text DEFAULT NULL::text)
 RETURNS dg_production_reconciliation_runs
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%rowtype;
  v_authority text;
  v_clean_idempotency_key text;
  v_existing public.dg_production_reconciliation_runs%rowtype;
  v_created public.dg_production_reconciliation_runs%rowtype;
begin

  -- ----------------------------------------------------------
  -- AUTHENTICATION / AUTHORIZATION
  -- ----------------------------------------------------------

  if v_actor is null then
    raise exception using
      message = 'production_reconciliation.authentication_required';
  end if;

  select *
  into v_profile
  from public.dg_user_profiles as profile
  where profile.user_id = v_actor;

  if not found
    or not v_profile.active
  then
    raise exception using
      message = 'production_reconciliation.active_profile_required';
  end if;

  if not exists (
    select 1
    from public.dg_user_permissions as permission
    where permission.user_id = v_actor
      and permission.permission_key = 'production'
      and permission.access_level = 'use'
  ) then
    raise exception using
      message = 'production_reconciliation.use_permission_required';
  end if;


  -- ----------------------------------------------------------
  -- INPUT VALIDATION
  -- ----------------------------------------------------------

  if p_run_type is null
    or btrim(p_run_type) not in (
      'preview',
      'apply',
      'cutover'
    )
  then
    raise exception using
      message = 'production_reconciliation.invalid_run_type';
  end if;

  if p_window_start is null
    or p_window_end is null
    or p_window_start > p_window_end
    or p_window_end - p_window_start > 366
  then
    raise exception using
      message = 'production_reconciliation.invalid_window';
  end if;

  if p_summary is null
    or jsonb_typeof(p_summary) <> 'object'
  then
    raise exception using
      message = 'production_reconciliation.invalid_summary';
  end if;

  if p_metadata is null
    or jsonb_typeof(p_metadata) <> 'object'
  then
    raise exception using
      message = 'production_reconciliation.invalid_metadata';
  end if;

  v_clean_idempotency_key :=
    nullif(btrim(p_idempotency_key), '');

  if v_clean_idempotency_key is not null
    and length(v_clean_idempotency_key) > 500
  then
    raise exception using
      message = 'production_reconciliation.invalid_idempotency_key';
  end if;


  -- ----------------------------------------------------------
  -- READ CURRENT AUTHORITY
  -- ----------------------------------------------------------

  select nullif(btrim(s.value), '')
  into v_authority
  from public.dg_settings as s
  where s.key = 'productionScheduleAuthority';

  if v_authority is null
    or v_authority not in ('google', 'doorgo')
  then
    raise exception using
      message = 'production_reconciliation.invalid_authority_setting';
  end if;


  -- ----------------------------------------------------------
  -- IDEMPOTENT REPLAY
  -- ----------------------------------------------------------

  if v_clean_idempotency_key is not null then

    select r.*
    into v_existing
    from public.dg_production_reconciliation_runs as r
    where r.source_system = 'google_calendar'
      and r.idempotency_key = v_clean_idempotency_key;

    if found then

      if v_existing.run_type <> btrim(p_run_type)
        or v_existing.window_start <> p_window_start
        or v_existing.window_end <> p_window_end
        or v_existing.summary <> p_summary
        or v_existing.metadata <> p_metadata
      then
        raise exception using
          message =
            'production_reconciliation.idempotency_conflict';
      end if;

      return v_existing;
    end if;

  end if;


  -- ----------------------------------------------------------
  -- APPEND IMMUTABLE RUN RECORD
  -- ----------------------------------------------------------

  insert into public.dg_production_reconciliation_runs (
    run_type,
    authority,
    window_start,
    window_end,
    actor_user_id,
    actor_display_name_snapshot,
    source_system,
    idempotency_key,
    summary,
    metadata
  )
  values (
    btrim(p_run_type),
    v_authority,
    p_window_start,
    p_window_end,
    v_actor,
    v_profile.display_name,
    'google_calendar',
    v_clean_idempotency_key,
    p_summary,
    p_metadata
  )
  returning *
  into v_created;

  return v_created;

end;
$function$
;
CREATE FUNCTION public.reject_production_booking_completion_event_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
BEGIN
  IF TG_OP = 'DELETE' AND pg_catalog.current_setting('doorgo.manager_job_delete', true) = 'authorized' THEN RETURN OLD; END IF;
  IF TG_OP = 'UPDATE' AND OLD.actor_user_id IS NOT NULL AND NEW.actor_user_id IS NULL AND ROW(
    NEW.event_id,NEW.command_id,NEW.booking_id,NEW.production_date,NEW.action_type,NEW.actor_display_name_snapshot,
    NEW.occurred_at,NEW.previous_completed_at,NEW.resulting_completed_at,NEW.reopen_reason,NEW.created_at
  ) IS NOT DISTINCT FROM ROW(
    OLD.event_id,OLD.command_id,OLD.booking_id,OLD.production_date,OLD.action_type,OLD.actor_display_name_snapshot,
    OLD.occurred_at,OLD.previous_completed_at,OLD.resulting_completed_at,OLD.reopen_reason,OLD.created_at
  ) THEN RETURN NEW; END IF;
  RAISE EXCEPTION 'Production booking completion history is immutable';
END;
$function$
;
CREATE FUNCTION public.reject_production_booking_delete_event_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN RAISE EXCEPTION USING MESSAGE='production_booking_delete.history_immutable';RETURN NULL;END;$function$
;
CREATE FUNCTION public.reject_production_booking_move_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
BEGIN
  IF TG_OP = 'DELETE' AND pg_catalog.current_setting('doorgo.manager_job_delete', true) = 'authorized' THEN RETURN OLD; END IF;
  IF TG_OP = 'UPDATE' AND OLD.actor_user_id IS NOT NULL AND NEW.actor_user_id IS NULL AND ROW(
    NEW.move_id,NEW.command_id,NEW.booking_id,NEW.from_production_date,NEW.to_production_date,NEW.shop_hours_snapshot,
    NEW.actor_display_name_snapshot,NEW.moved_at,NEW.original_updated_at_snapshot,NEW.wholly_unstarted_acknowledged,NEW.source_system,NEW.created_at,
    NEW.action_type,NEW.reason,NEW.destination_was_closed,NEW.closed_date_override_acknowledged
  ) IS NOT DISTINCT FROM ROW(
    OLD.move_id,OLD.command_id,OLD.booking_id,OLD.from_production_date,OLD.to_production_date,OLD.shop_hours_snapshot,
    OLD.actor_display_name_snapshot,OLD.moved_at,OLD.original_updated_at_snapshot,OLD.wholly_unstarted_acknowledged,OLD.source_system,OLD.created_at,
    OLD.action_type,OLD.reason,OLD.destination_was_closed,OLD.closed_date_override_acknowledged
  ) THEN RETURN NEW; END IF;
  RAISE EXCEPTION 'Production booking move history is immutable';
END;
$function$
;
CREATE FUNCTION public.reject_production_reconciliation_run_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  raise exception
    'Production reconciliation run history is immutable; append a new run instead';
end;
$function$
;
CREATE FUNCTION public.reject_production_status_event_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
BEGIN
  IF TG_OP = 'DELETE' AND pg_catalog.current_setting('doorgo.manager_job_delete', true) = 'authorized' THEN RETURN OLD; END IF;
  RAISE EXCEPTION 'Production status events are immutable; append a correcting event instead';
END;
$function$
;
CREATE FUNCTION public.reopen_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text)
 RETURNS TABLE(event_id uuid, booking_id text, production_date date, previous_completed_at timestamp with time zone, resulting_completed_at timestamp with time zone, occurred_at timestamp with time zone, action_type text, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_reason text := NULLIF(pg_catalog.btrim(p_reason), '');
  v_existing public.dg_production_booking_completion_events%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_event_id uuid := extensions.gen_random_uuid();
  v_occurred_at timestamptz;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.authentication_required';
  END IF;

  SELECT *
    INTO v_profile
    FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor;

  IF NOT FOUND
    OR NOT v_profile.active
    OR v_profile.display_name IS NULL
    OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.active_profile_required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM public.dg_user_permissions AS permission
      WHERE permission.user_id = v_actor
        AND permission.permission_key = 'production'
        AND permission.access_level = 'use'
  ) THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.permission_required';
  END IF;

  IF p_command_id IS NULL
    OR p_booking_id IS NULL
    OR p_expected_production_date IS NULL
    OR p_expected_completed_at IS NULL
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_request';
  END IF;

  IF p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
    OR pg_catalog.length(p_booking_id) NOT BETWEEN 1 AND 500
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_booking_id';
  END IF;

  IF v_reason IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.reason_required';
  END IF;
  IF pg_catalog.length(v_reason) > 500 THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.invalid_reason';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_completion_command:' || p_command_id::text,
      0
    )
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      'dg_production_booking_move_booking:' || p_booking_id,
      0
    )
  );

  SELECT *
    INTO v_existing
    FROM public.dg_production_booking_completion_events AS completion_event
    WHERE completion_event.command_id = p_command_id;

  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor
      OR v_existing.booking_id IS DISTINCT FROM p_booking_id
      OR v_existing.production_date IS DISTINCT FROM p_expected_production_date
      OR v_existing.action_type IS DISTINCT FROM 'reopened'
      OR v_existing.previous_completed_at IS DISTINCT FROM p_expected_completed_at
      OR v_existing.resulting_completed_at IS NOT NULL
      OR v_existing.reopen_reason IS DISTINCT FROM v_reason
    THEN
      RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.command_uuid_collision';
    END IF;

    RETURN QUERY
    SELECT
      v_existing.event_id,
      v_existing.booking_id,
      v_existing.production_date,
      v_existing.previous_completed_at,
      v_existing.resulting_completed_at,
      v_existing.occurred_at,
      v_existing.action_type,
      'reopened'::text;
    RETURN;
  END IF;

  SELECT *
    INTO v_booking
    FROM public.dg_production_bookings AS booking
    WHERE booking.booking_id = p_booking_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.not_found';
  END IF;

  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.stale_booking';
  END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production'
    OR v_booking.deleted_at IS NOT NULL
    OR v_booking.cancelled_at IS NOT NULL
    OR v_booking.status IS DISTINCT FROM 'active'
    OR v_booking.schedule_status IS DISTINCT FROM 'confirmed'
    OR v_booking.board_visible IS NOT DISTINCT FROM false
    OR v_booking.locked IS NOT DISTINCT FROM true
  THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.ineligible_booking';
  END IF;
  IF v_booking.completed_at IS NULL THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.not_completed';
  END IF;
  IF v_booking.completed_at IS DISTINCT FROM p_expected_completed_at THEN
    RAISE EXCEPTION USING MESSAGE = 'production_booking_completion.stale_booking';
  END IF;

  v_occurred_at := pg_catalog.clock_timestamp();

  UPDATE public.dg_production_bookings AS booking
  SET completed_at = NULL
  WHERE booking.booking_id = p_booking_id;

  INSERT INTO public.dg_production_booking_completion_events (
    event_id,
    command_id,
    booking_id,
    production_date,
    action_type,
    actor_user_id,
    actor_display_name_snapshot,
    occurred_at,
    previous_completed_at,
    resulting_completed_at,
    reopen_reason,
    created_at
  ) VALUES (
    v_event_id,
    p_command_id,
    p_booking_id,
    v_current_date,
    'reopened',
    v_actor,
    pg_catalog.btrim(v_profile.display_name),
    v_occurred_at,
    v_booking.completed_at,
    NULL,
    v_reason,
    v_occurred_at
  );

  RETURN QUERY
  SELECT
    v_event_id,
    p_booking_id,
    v_current_date,
    v_booking.completed_at,
    NULL::timestamptz,
    v_occurred_at,
    'reopened'::text,
    'reopened'::text;
END;
END;
$function$
;
CREATE FUNCTION public.reorder_calendar_items(p_scheduled_date date, p_expected_keys text[], p_ordered_keys text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false); v_current text[]; v_key text; v_pos bigint; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));
  PERFORM 1 FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_scheduled_date AND b.deleted_at IS NULL AND b.cancelled_at IS NULL FOR UPDATE;
  PERFORM 1 FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_scheduled_date AND i.deleted_at IS NULL FOR UPDATE;
  SELECT COALESCE(pg_catalog.array_agg(x.key ORDER BY x.day_order,x.key),ARRAY[]::text[]) INTO v_current FROM (
    SELECT 'production:'||b.booking_id AS key,b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_scheduled_date AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.status='active' AND b.schedule_status='confirmed' AND b.board_visible IS DISTINCT FROM false
    UNION ALL SELECT 'item:'||i.item_id::text,i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_scheduled_date AND i.deleted_at IS NULL
  ) x;
  IF v_current IS DISTINCT FROM p_expected_keys THEN RAISE EXCEPTION USING MESSAGE='calendar_item.stale_order'; END IF;
  IF pg_catalog.cardinality(p_ordered_keys)<>pg_catalog.cardinality(v_current) OR NOT (p_ordered_keys @> v_current AND v_current @> p_ordered_keys)
    OR (SELECT pg_catalog.count(DISTINCT k) FROM pg_catalog.unnest(p_ordered_keys) k)<>pg_catalog.cardinality(v_current)
  THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_order'; END IF;
  IF EXISTS(SELECT 1 FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM p_scheduled_date AND b.completed_at IS NOT NULL
      AND pg_catalog.array_position(v_current,'production:'||b.booking_id) IS DISTINCT FROM pg_catalog.array_position(p_ordered_keys,'production:'||b.booking_id))
    OR EXISTS(SELECT 1 FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM p_scheduled_date AND i.deleted_at IS NULL AND i.completed_at IS NOT NULL
      AND pg_catalog.array_position(v_current,'item:'||i.item_id::text) IS DISTINCT FROM pg_catalog.array_position(p_ordered_keys,'item:'||i.item_id::text))
  THEN RAISE EXCEPTION USING MESSAGE='calendar_item.completed_item'; END IF;
  FOR v_key,v_pos IN SELECT k,ordinality FROM pg_catalog.unnest(p_ordered_keys) WITH ORDINALITY q(k,ordinality) LOOP
    IF v_key LIKE 'production:%' THEN
      UPDATE public.dg_production_bookings SET day_order=v_pos*1024,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=pg_catalog.substr(v_key,12);
    ELSIF v_key LIKE 'item:%' THEN
      UPDATE public.dg_calendar_items SET day_order=v_pos*1024,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=pg_catalog.substr(v_key,6)::uuid;
    ELSE RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_order'; END IF;
  END LOOP;
  RETURN pg_catalog.jsonb_build_object('ordered_keys',p_ordered_keys,'updated_at',v_now);
END; $function$
;
CREATE FUNCTION public.reorder_production_day(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[])
 RETURNS TABLE(booking_id text, day_order bigint, updated_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_current_ids text[];
  v_distinct_count bigint;
  v_changed_at timestamptz := pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.authentication_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_profiles AS profile
    WHERE profile.user_id = v_actor AND profile.active = true
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.active_profile_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'production'
      AND permission.access_level = 'use'
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.permission_required'; END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.dg_user_permissions AS permission
    WHERE permission.user_id = v_actor
      AND permission.permission_key = 'calendar'
      AND permission.access_level = 'use'
  ) THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.permission_required'; END IF;
  IF p_production_date IS NULL OR p_expected_booking_ids IS NULL OR p_ordered_booking_ids IS NULL
  THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.invalid_request'; END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('dg_production_day_order:' || p_production_date::text, 0)
  );
  PERFORM 1 FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_production_date
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL AND booking.cancelled_at IS NULL
    AND booking.status = 'active' AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false
  FOR UPDATE;

  SELECT COALESCE(pg_catalog.array_agg(booking.booking_id ORDER BY booking.day_order, booking.title ASC NULLS LAST, booking.booking_id), ARRAY[]::text[])
    INTO v_current_ids
  FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_production_date
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL AND booking.cancelled_at IS NULL
    AND booking.status = 'active' AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false;

  IF v_current_ids IS DISTINCT FROM p_expected_booking_ids
  THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.stale_day'; END IF;
  SELECT pg_catalog.count(DISTINCT item) INTO v_distinct_count
  FROM pg_catalog.unnest(p_ordered_booking_ids) AS requested(item);
  IF pg_catalog.cardinality(p_ordered_booking_ids) <> pg_catalog.cardinality(v_current_ids)
    OR v_distinct_count <> pg_catalog.cardinality(v_current_ids)
    OR NOT (p_ordered_booking_ids @> v_current_ids AND v_current_ids @> p_ordered_booking_ids)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_day_order.invalid_order'; END IF;

  UPDATE public.dg_production_bookings AS booking
  SET day_order = requested.ordinality * 1024,
      updated_at = v_changed_at
  FROM pg_catalog.unnest(p_ordered_booking_ids) WITH ORDINALITY AS requested(booking_id, ordinality)
  WHERE booking.booking_id = requested.booking_id;

  RETURN QUERY
  SELECT booking.booking_id, booking.day_order, booking.updated_at
  FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_production_date
    AND booking.booking_kind = 'production'
    AND booking.deleted_at IS NULL AND booking.cancelled_at IS NULL
    AND booking.status = 'active' AND booking.schedule_status = 'confirmed'
    AND booking.board_visible IS DISTINCT FROM false
  ORDER BY booking.day_order, booking.title ASC NULLS LAST, booking.booking_id;
END;
END;
$function$
;
CREATE FUNCTION public.reorder_production_needs_attention(p_expected_booking_ids text[], p_ordered_booking_ids text[])
 RETURNS TABLE(booking_id text, day_order bigint, updated_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid(); v_current_ids text[]; v_distinct_count bigint; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.authentication_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true)
  THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='production' AND p.access_level='use')
    OR NOT EXISTS (SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='calendar' AND p.access_level='use')
  THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.permission_required'; END IF;
  IF p_expected_booking_ids IS NULL OR p_ordered_booking_ids IS NULL THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.invalid_request'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_needs_attention_order',0));
  PERFORM 1 FROM public.dg_production_bookings b WHERE b.production_date IS NULL AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
    AND b.board_visible IS DISTINCT FROM false FOR UPDATE;
  SELECT COALESCE(pg_catalog.array_agg(b.booking_id ORDER BY b.day_order,b.title ASC NULLS LAST,b.booking_id),ARRAY[]::text[])
  INTO v_current_ids FROM public.dg_production_bookings b WHERE b.production_date IS NULL AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.status='active' AND b.schedule_status='confirmed' AND b.board_visible IS DISTINCT FROM false;
  IF v_current_ids IS DISTINCT FROM p_expected_booking_ids THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.stale_order'; END IF;
  SELECT pg_catalog.count(DISTINCT item) INTO v_distinct_count FROM pg_catalog.unnest(p_ordered_booking_ids) item;
  IF pg_catalog.cardinality(p_ordered_booking_ids)<>pg_catalog.cardinality(v_current_ids) OR v_distinct_count<>pg_catalog.cardinality(v_current_ids)
    OR NOT (p_ordered_booking_ids @> v_current_ids AND v_current_ids @> p_ordered_booking_ids)
  THEN RAISE EXCEPTION USING MESSAGE='production_needs_attention.invalid_order'; END IF;
  UPDATE public.dg_production_bookings b SET day_order=requested.ordinality*1024,updated_at=v_now
  FROM pg_catalog.unnest(p_ordered_booking_ids) WITH ORDINALITY requested(booking_id,ordinality) WHERE b.booking_id=requested.booking_id;
  RETURN QUERY SELECT b.booking_id,b.day_order,b.updated_at FROM public.dg_production_bookings b
    WHERE b.production_date IS NULL AND b.booking_id=ANY(p_ordered_booking_ids) ORDER BY b.day_order;
END;
END;
$function$
;
CREATE FUNCTION public.reschedule_production_booking(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean)
 RETURNS TABLE(move_id uuid, booking_id text, previous_production_date date, new_production_date date, shop_hours numeric, moved_at timestamp with time zone, action_type text, destination_was_closed boolean, status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid();
  v_profile public.dg_user_profiles%ROWTYPE;
  v_today date;
  v_reason text := NULLIF(pg_catalog.btrim(p_backdate_reason), '');
  v_action_type text;
  v_destination_was_closed boolean;
  v_existing public.dg_production_booking_moves%ROWTYPE;
  v_booking public.dg_production_bookings%ROWTYPE;
  v_current_date date;
  v_destination_order bigint;
  v_move_id uuid := extensions.gen_random_uuid();
  v_moved_at timestamptz := pg_catalog.clock_timestamp();
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS profile WHERE profile.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active OR v_profile.display_name IS NULL OR pg_catalog.length(pg_catalog.btrim(v_profile.display_name)) = 0
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS permission WHERE permission.user_id = v_actor AND permission.permission_key = 'production' AND permission.access_level = 'use')
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.permission_required'; END IF;
  IF p_command_id IS NULL OR p_booking_id IS NULL OR p_expected_production_date IS NULL OR p_destination_production_date IS NULL OR p_wholly_unstarted_acknowledged IS NULL OR p_closed_date_override_acknowledged IS NULL
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_request'; END IF;
  IF pg_catalog.length(pg_catalog.btrim(p_booking_id)) = 0 OR pg_catalog.length(p_booking_id) > 500 OR p_booking_id IS DISTINCT FROM pg_catalog.btrim(p_booking_id)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_booking_id'; END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_command:' || p_command_id::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_booking_moves AS move WHERE move.command_id = p_command_id;
  IF FOUND THEN
    IF v_existing.actor_user_id IS DISTINCT FROM v_actor OR v_existing.booking_id IS DISTINCT FROM p_booking_id OR v_existing.from_production_date IS DISTINCT FROM p_expected_production_date OR v_existing.to_production_date IS DISTINCT FROM p_destination_production_date OR v_existing.wholly_unstarted_acknowledged IS DISTINCT FROM p_wholly_unstarted_acknowledged OR v_existing.reason IS DISTINCT FROM v_reason OR v_existing.action_type NOT IN ('reschedule', 'backdate') OR v_existing.closed_date_override_acknowledged IS DISTINCT FROM p_closed_date_override_acknowledged
    THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.command_uuid_collision'; END IF;
    RETURN QUERY SELECT v_existing.move_id, v_existing.booking_id, v_existing.from_production_date, v_existing.to_production_date, v_existing.shop_hours_snapshot, v_existing.moved_at, v_existing.action_type, v_existing.destination_was_closed, 'moved'::text;
    RETURN;
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_booking_move_booking:' || p_booking_id, 0));
  IF p_expected_production_date <= p_destination_production_date THEN
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_expected_production_date::text, 0));
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_destination_production_date::text, 0));
  ELSE
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_destination_production_date::text, 0));
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_day_order:' || p_expected_production_date::text, 0));
  END IF;
  SELECT * INTO v_booking FROM public.dg_production_bookings AS booking WHERE booking.booking_id = p_booking_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.not_found'; END IF;
  v_today := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_current_date := public.parse_production_booking_date(v_booking.production_date);
  IF v_current_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.ineligible_booking'; END IF;
  IF v_current_date IS DISTINCT FROM p_expected_production_date THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.stale_booking'; END IF;
  IF v_current_date = p_destination_production_date THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.no_change'; END IF;
  v_action_type := CASE WHEN p_destination_production_date < v_today THEN 'backdate' ELSE 'reschedule' END;
  IF v_action_type = 'backdate' THEN
    IF v_reason IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.backdate_reason_required'; END IF;
    IF pg_catalog.length(v_reason) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_backdate_reason'; END IF;
  ELSIF v_reason IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_backdate_reason';
  ELSE v_reason := NULL; END IF;
  IF v_booking.booking_kind IS DISTINCT FROM 'production' OR v_booking.deleted_at IS NOT NULL OR v_booking.cancelled_at IS NOT NULL OR v_booking.status IS DISTINCT FROM 'active' OR v_booking.schedule_status IS DISTINCT FROM 'confirmed' OR v_booking.board_visible IS NOT DISTINCT FROM false OR v_booking.locked IS NOT DISTINCT FROM true OR v_booking.completed_at IS NOT NULL OR pg_catalog.length(pg_catalog.btrim(v_booking.booking_id)) = 0 OR v_booking.shop_hours IS NULL OR v_booking.shop_hours < 0 OR v_booking.shop_hours > 99999999.99 OR v_booking.shop_hours <> pg_catalog.trunc(v_booking.shop_hours, 2)
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.ineligible_booking'; END IF;
  IF v_current_date <= v_today AND p_wholly_unstarted_acknowledged IS DISTINCT FROM true
  THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.acknowledgement_required'; END IF;
  SELECT EXISTS (SELECT 1 FROM public.dg_daily_capacity AS capacity WHERE capacity.production_date = p_destination_production_date AND capacity.is_closed IS TRUE) INTO v_destination_was_closed;
  IF v_destination_was_closed AND p_closed_date_override_acknowledged IS DISTINCT FROM true THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.closed_date_override_required'; END IF;
  IF NOT v_destination_was_closed AND p_closed_date_override_acknowledged IS DISTINCT FROM false THEN RAISE EXCEPTION USING MESSAGE = 'production_booking_reschedule.invalid_request'; END IF;

  SELECT COALESCE(pg_catalog.max(booking.day_order), 0) + 1024 INTO v_destination_order
  FROM public.dg_production_bookings AS booking
  WHERE public.parse_production_booking_date(booking.production_date) = p_destination_production_date;
  UPDATE public.dg_production_bookings AS booking
  SET production_date = pg_catalog.to_char(p_destination_production_date, 'YYYY-MM-DD'), day_order = v_destination_order, updated_at = v_moved_at
  WHERE booking.booking_id = p_booking_id;
  INSERT INTO public.dg_production_booking_moves (move_id, command_id, booking_id, from_production_date, to_production_date, shop_hours_snapshot, actor_user_id, actor_display_name_snapshot, moved_at, original_updated_at_snapshot, wholly_unstarted_acknowledged, source_system, created_at, action_type, reason, destination_was_closed, closed_date_override_acknowledged)
  VALUES (v_move_id, p_command_id, p_booking_id, v_current_date, p_destination_production_date, v_booking.shop_hours::numeric(10,2), v_actor, pg_catalog.btrim(v_profile.display_name), v_moved_at, v_booking.updated_at, p_wholly_unstarted_acknowledged, 'doorgo_native', v_moved_at, v_action_type, v_reason, v_destination_was_closed, p_closed_date_override_acknowledged);
  RETURN QUERY SELECT v_move_id, p_booking_id, v_current_date, p_destination_production_date, v_booking.shop_hours::numeric(10,2), v_moved_at, v_action_type, v_destination_was_closed, 'moved'::text;
END;
END;
$function$
;
CREATE FUNCTION public.resolve_manager_capacity_configuration(p_date date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_location text:=public.dg_settings_scope(false);v_workweek uuid;v_result jsonb;
BEGIN
 SELECT v.workweek_version_id INTO v_workweek FROM public.dg_company_workweek_versions v WHERE v.company_location=v_location AND v.effective_from<=p_date ORDER BY v.effective_from DESC LIMIT 1;
 SELECT pg_catalog.jsonb_build_object('companyLocation',v_location,'date',p_date,'workingWeekdays',COALESCE((SELECT pg_catalog.jsonb_agg(w.weekday ORDER BY w.weekday) FROM public.dg_company_workweek_weekdays w WHERE w.workweek_version_id=v_workweek),'[1,2,3,4,5]'::jsonb),'staff',COALESCE(pg_catalog.jsonb_agg(row_value ORDER BY row_value->>'displayName'),'[]'::jsonb)) INTO v_result FROM(SELECT pg_catalog.jsonb_build_object('staffId',s.staff_id,'displayName',s.display_name,'active',s.active,'capacityRole',v.capacity_role,'effectiveFrom',v.effective_from,'weekday',w.weekday,'scheduledHours',w.scheduled_hours,'capacityHours',COALESCE(w.productive_hours,w.away_impact_hours))row_value FROM public.dg_capacity_staff s JOIN LATERAL(SELECT x.* FROM public.dg_staff_capacity_versions x WHERE x.staff_id=s.staff_id AND x.effective_from<=p_date ORDER BY x.effective_from DESC LIMIT 1)v ON true JOIN public.dg_staff_capacity_weekdays w ON w.capacity_version_id=v.capacity_version_id AND w.weekday=(EXTRACT(DOW FROM p_date))::smallint WHERE s.company_location=v_location)x;
 RETURN v_result;
END $function$
;
CREATE FUNCTION public.retire_deleted_fulfillment_portion_item()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL THEN
    UPDATE public.dg_calendar_items SET deleted_at=NEW.deleted_at,deleted_by_user_id=NEW.deleted_by_user_id,revision=revision+1,updated_at=NEW.deleted_at,updated_by_user_id=NEW.deleted_by_user_id
    WHERE current_portion_id=NEW.portion_id AND deleted_at IS NULL AND completed_at IS NULL;
  END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.revise_production_flow_checkpoint(p_new_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric DEFAULT NULL::numeric, p_calculation_version text DEFAULT NULL::text, p_note text DEFAULT NULL::text)
 RETURNS dg_production_flow_checkpoints
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid(); v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_note text := NULLIF(pg_catalog.btrim(p_note), ''); v_version text := NULLIF(pg_catalog.btrim(p_calculation_version), '');
  v_existing public.dg_production_flow_checkpoints%ROWTYPE; v_current public.dg_production_flow_checkpoints%ROWTYPE; v_prior public.dg_production_flow_checkpoints%ROWTYPE; v_result public.dg_production_flow_checkpoints%ROWTYPE;
  v_series_count bigint; v_row_count bigint; v_min_revision integer; v_max_revision integer;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS p WHERE p.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS p WHERE p.user_id = v_actor AND p.permission_key = 'production_checkpoints' AND p.access_level = 'use') THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.permission_required'; END IF;
  IF p_new_checkpoint_id IS NULL OR p_expected_checkpoint_id IS NULL OR p_expected_revision_number IS NULL OR p_production_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_request'; END IF;
  IF p_production_date > v_today THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.future_date_not_allowed'; END IF;
  IF p_opening_carry_hours IS NULL OR p_opening_carry_hours < 0 OR p_opening_carry_hours > 99999999.99
    OR p_calculated_opening_carry_snapshot < 0 OR p_calculated_opening_carry_snapshot > 99999999.99
  THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_carry_value'; END IF;
  IF p_opening_carry_hours <> pg_catalog.trunc(p_opening_carry_hours, 2) OR (p_calculated_opening_carry_snapshot IS NOT NULL AND p_calculated_opening_carry_snapshot <> pg_catalog.trunc(p_calculated_opening_carry_snapshot, 2)) THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.too_many_decimal_places'; END IF;
  IF pg_catalog.length(v_note) > 500 OR pg_catalog.length(v_version) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_too_long'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint_command:' || p_new_checkpoint_id::text, 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint:' || p_production_date::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = p_new_checkpoint_id;
  IF FOUND THEN
    SELECT * INTO v_prior FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = v_existing.supersedes_checkpoint_id;
    IF v_existing.recorded_by_user_id IS DISTINCT FROM v_actor OR v_existing.production_date IS DISTINCT FROM p_production_date
      OR v_existing.supersedes_checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_existing.revision_number IS DISTINCT FROM p_expected_revision_number + 1
      OR v_existing.opening_carry_hours IS DISTINCT FROM p_opening_carry_hours OR v_existing.calculated_opening_carry_snapshot IS DISTINCT FROM p_calculated_opening_carry_snapshot
      OR v_existing.adjustment_hours_snapshot IS DISTINCT FROM (
        CASE
          WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL
          ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot
        END
      )
      OR v_existing.calculation_version IS DISTINCT FROM v_version OR v_existing.note IS DISTINCT FROM v_note OR v_existing.confirmed_at IS NULL
      OR NOT FOUND OR v_prior.revision_number IS DISTINCT FROM p_expected_revision_number OR v_prior.confirmed_at IS NULL
    THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    RETURN v_existing;
  END IF;
  SELECT count(DISTINCT c.checkpoint_series_id), count(*), min(c.revision_number), max(c.revision_number)
    INTO v_series_count, v_row_count, v_min_revision, v_max_revision
    FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date;
  IF v_row_count = 0 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_series_count <> 1 OR v_min_revision <> 1 OR v_row_count <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  SELECT * INTO v_current FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date AND c.checkpoint_status = 'confirmed' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_current.revision_number <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  IF v_current.checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_current.revision_number IS DISTINCT FROM p_expected_revision_number THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.stale_revision'; END IF;
  UPDATE public.dg_production_flow_checkpoints AS c SET checkpoint_status = 'superseded', superseded_by_checkpoint_id = p_new_checkpoint_id WHERE c.checkpoint_id = v_current.checkpoint_id;
  INSERT INTO public.dg_production_flow_checkpoints (checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status, revision_number, supersedes_checkpoint_id, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version, note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system)
  VALUES (p_new_checkpoint_id, v_current.checkpoint_series_id, p_production_date, p_opening_carry_hours, 'confirmed', v_current.revision_number + 1, v_current.checkpoint_id, p_calculated_opening_carry_snapshot, CASE WHEN p_calculated_opening_carry_snapshot IS NULL THEN NULL ELSE p_opening_carry_hours - p_calculated_opening_carry_snapshot END, v_version, v_note, v_actor, 'office_user', pg_catalog.clock_timestamp(), v_actor, 'doorgo_office') RETURNING * INTO v_result;
  RETURN v_result;
END;
END;
$function$
;
CREATE FUNCTION public.save_calendar_item_edit(p_command_id uuid, p_expected jsonb, p_values jsonb, p_closed_acknowledged boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE actor uuid:=public.dg_calendar_require_use(false); key text:=p_expected->>'key'; b public.dg_production_bookings%ROWTYPE; i public.dg_calendar_items%ROWTYPE; j public.dg_native_jobs%ROWTYPE; jid uuid; old jsonb; result jsonb;
 name text:=NULLIF(btrim(p_values->>'name'),''); so text:=NULLIF(btrim(p_values->>'salesOrder'),''); v_salesperson text:=NULLIF(btrim(p_values->>'salesperson'),''); hours numeric:=NULLIF(p_values->>'shopHours','')::numeric; dest date:=NULLIF(p_values->>'date','')::date; current_date_value date; now_value timestamptz:=clock_timestamp(); identifier text; identifier_kind text;
BEGIN
 IF p_command_id IS NULL OR key IS NULL OR name IS NULL OR jsonb_typeof(p_values)<>'object' OR EXISTS(SELECT 1 FROM jsonb_object_keys(p_values) x WHERE x NOT IN('name','salesOrder','salesperson','shopHours','date','timing','fulfillmentNote')) THEN RAISE EXCEPTION 'calendar_edit.invalid_request'; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended('calendar_edit:'||p_command_id::text,0));
 IF EXISTS(SELECT 1 FROM public.dg_calendar_edit_events WHERE command_id=p_command_id) THEN RAISE EXCEPTION 'calendar_edit.duplicate_command'; END IF;
 -- Lock the authoritative Job before its synchronized booking/item, matching Job updates.
 IF key LIKE 'item:%' THEN SELECT linked_internal_job_id INTO jid FROM public.dg_calendar_items WHERE item_id=substring(key FROM 6)::uuid;
 ELSE SELECT linked_internal_job_id INTO jid FROM public.dg_production_bookings WHERE booking_id=key; END IF;
 IF jid IS NOT NULL THEN
  SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=jid AND archived_at IS NULL FOR UPDATE;
  IF NOT FOUND OR j.revision IS DISTINCT FROM (p_expected->>'jobRevision')::bigint OR jid IS DISTINCT FROM (p_expected->>'linkedJobId')::uuid THEN RAISE EXCEPTION 'calendar_edit.stale_job'; END IF;
 END IF;
 IF key LIKE 'item:%' THEN
  SELECT * INTO i FROM public.dg_calendar_items WHERE item_id=substring(key FROM 6)::uuid AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND OR i.item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION 'calendar_edit.not_found'; END IF;
  IF i.revision IS DISTINCT FROM (p_expected->>'revision')::bigint OR i.linked_internal_job_id IS DISTINCT FROM jid THEN RAISE EXCEPTION 'calendar_edit.stale_item'; END IF;
  IF i.completed_at IS NOT NULL THEN RAISE EXCEPTION 'calendar_edit.completed'; END IF;
  IF i.current_portion_id IS NOT NULL AND so IS DISTINCT FROM i.sales_order THEN RAISE EXCEPTION 'calendar_edit.order_identity_read_only'; END IF;
  current_date_value:=i.scheduled_date;
 ELSE
  SELECT * INTO b FROM public.dg_production_bookings WHERE booking_id=key FOR UPDATE;
  IF NOT FOUND OR b.deleted_at IS NOT NULL OR b.cancelled_at IS NOT NULL OR b.status IS DISTINCT FROM 'active' OR b.schedule_status IS DISTINCT FROM 'confirmed' OR b.booking_kind<>'production' OR b.board_visible IS FALSE THEN RAISE EXCEPTION 'calendar_edit.not_found'; END IF;
  IF b.updated_at IS DISTINCT FROM (p_expected->>'updatedAt')::timestamptz OR b.linked_internal_job_id IS DISTINCT FROM jid THEN RAISE EXCEPTION 'calendar_edit.stale_item'; END IF;
  IF b.completed_at IS NOT NULL OR b.locked IS TRUE THEN RAISE EXCEPTION 'calendar_edit.completed_or_locked'; END IF;
  IF v_salesperson IS NULL OR (hours IS NOT NULL AND (hours<0 OR hours>99999999.99 OR hours<>trunc(hours,2))) THEN RAISE EXCEPTION 'calendar_edit.invalid_request'; END IF;
  current_date_value:=public.parse_production_booking_date(b.production_date);
 END IF;
 old:=public.calendar_item_edit_snapshot(key);
 IF dest IS DISTINCT FROM current_date_value AND dest IS NOT NULL AND EXISTS(SELECT 1 FROM public.dg_daily_capacity WHERE production_date=dest AND is_closed=true) AND p_closed_acknowledged IS NOT TRUE THEN RAISE EXCEPTION 'calendar_edit.closed_acknowledgement_required'; END IF;
 IF key LIKE 'item:%' THEN
  IF dest IS DISTINCT FROM current_date_value THEN PERFORM public.move_calendar_item(extensions.gen_random_uuid(),i.item_id,i.revision,dest,p_closed_acknowledged); END IF;
  IF jid IS NOT NULL THEN UPDATE public.dg_native_jobs SET customer=name,notes=NULLIF(p_values->>'fulfillmentNote',''),revision=revision+1,updated_at=now_value,updated_by_user_id=actor WHERE internal_job_id=jid; END IF;
  UPDATE public.dg_calendar_items SET customer_name=name,sales_order=so,salesperson=v_salesperson,timing=NULLIF(p_values->>'timing',''),fulfillment_note=CASE WHEN jid IS NULL THEN NULLIF(p_values->>'fulfillmentNote','') ELSE NULL END,revision=revision+1,updated_at=now_value,updated_by_user_id=actor WHERE item_id=i.item_id;
 ELSE
  -- Existing placement contract retains date validation, ordering, Shop Date sync and move audit.
  IF dest IS DISTINCT FROM current_date_value THEN PERFORM public.calendar_place_production_booking(extensions.gen_random_uuid(),key,current_date_value,dest,false,NULL,p_closed_acknowledged); END IF;
  IF jid IS NOT NULL THEN
   IF so IS DISTINCT FROM j.biztrack_sales_order AND EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE linked_internal_job_id=jid AND deleted_at IS NULL) THEN RAISE EXCEPTION 'calendar_edit.order_identity_read_only';END IF;
   -- Same native Job identifier rules as dg_update_native_job; legacy SO identity is immutable.
   IF j.origin='legacy_transfer' THEN identifier:=j.visible_identifier; identifier_kind:=j.visible_identifier_kind; IF j.legacy_identifier_kind='biztrack_sales_order' THEN IF so IS DISTINCT FROM j.biztrack_sales_order THEN RAISE EXCEPTION 'calendar_edit.order_identity_read_only'; END IF; so:=j.biztrack_sales_order; END IF;
   ELSIF so IS NULL THEN identifier:=j.door_go_reference;identifier_kind:='door_go_reference'; ELSE identifier:=so;identifier_kind:='biztrack_sales_order';END IF;
   IF EXISTS(SELECT 1 FROM public.dg_native_jobs other WHERE other.internal_job_id<>jid AND so IS NOT NULL AND lower(btrim(other.biztrack_sales_order))=lower(so)) THEN RAISE EXCEPTION 'native_job.duplicate_sales_order';END IF;
   UPDATE public.dg_native_jobs SET customer=name,biztrack_sales_order=so,visible_identifier=identifier,visible_identifier_kind=identifier_kind,salesperson=v_salesperson,shop_hours=hours,shop_date=dest,shop_date_source=CASE WHEN dest IS DISTINCT FROM j.shop_date THEN CASE WHEN dest IS NULL THEN NULL ELSE 'Manual' END ELSE j.shop_date_source END,shop_hours_source=CASE WHEN hours IS DISTINCT FROM j.shop_hours THEN CASE WHEN hours IS NULL THEN NULL ELSE 'Manual' END ELSE j.shop_hours_source END,revision=revision+1,updated_at=now_value,updated_by_user_id=actor WHERE internal_job_id=jid;
  ELSE
   -- source prevents the existing inference trigger from turning an unlinked SO edit into a Job link.
   UPDATE public.dg_production_bookings SET title=name,job_id=so,salesperson=v_salesperson,shop_hours=hours,source='DoorGo Calendar',updated_at=now_value,updated_by=actor::text WHERE booking_id=key;
  END IF;
 END IF;
 result:=public.calendar_item_edit_snapshot(key);
 INSERT INTO public.dg_calendar_edit_events(command_id,item_key,actor_user_id,before_values,after_values) VALUES(p_command_id,key,actor,old,result);
 RETURN result;
END;$function$
;
CREATE FUNCTION public.save_capacity_closure(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint, p_start_date date, p_end_date date, p_title text, p_details text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE actor uuid:=auth.uid();location text:=public.dg_settings_scope(true);id uuid:=COALESCE(p_closure_id,extensions.gen_random_uuid());old public.dg_capacity_closures%ROWTYPE;BEGIN IF p_command_id IS NULL OR p_start_date IS NULL OR p_end_date<p_start_date OR p_end_date-p_start_date>366 OR NULLIF(pg_catalog.btrim(p_title),'')IS NULL THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_closure';END IF;IF EXISTS(SELECT 1 FROM public.dg_capacity_exception_events WHERE command_id=p_command_id)THEN RETURN id;END IF;IF p_closure_id IS NULL THEN INSERT INTO public.dg_capacity_closures(closure_id,company_location,start_date,end_date,title,details,created_by_user_id,updated_by_user_id)VALUES(id,location,p_start_date,p_end_date,pg_catalog.btrim(p_title),NULLIF(pg_catalog.btrim(p_details),''),actor,actor);ELSE SELECT*INTO old FROM public.dg_capacity_closures WHERE closure_id=id AND company_location=location AND deleted_at IS NULL FOR UPDATE;IF NOT FOUND OR old.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.stale_closure';END IF;UPDATE public.dg_capacity_closures SET start_date=p_start_date,end_date=p_end_date,title=pg_catalog.btrim(p_title),details=NULLIF(pg_catalog.btrim(p_details),''),revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=actor WHERE closure_id=id;PERFORM public.dg_recalculate_capacity_exception_range(location,old.start_date,old.end_date);END IF;INSERT INTO public.dg_capacity_exception_events(command_id,company_location,entity_type,entity_key,action_type,previous_values,new_values,actor_user_id)VALUES(p_command_id,location,'closure',id::text,CASE WHEN p_closure_id IS NULL THEN'create'ELSE'edit'END,CASE WHEN p_closure_id IS NULL THEN NULL ELSE pg_catalog.to_jsonb(old)END,pg_catalog.jsonb_build_object('startDate',p_start_date,'endDate',p_end_date,'title',p_title),actor);PERFORM public.dg_recalculate_capacity_exception_range(location,p_start_date,p_end_date);RETURN id;END$function$
;
CREATE FUNCTION public.save_capacity_override(p_command_id uuid, p_date date, p_override_capacity numeric, p_reason text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE actor uuid:=auth.uid();location text:=public.dg_settings_scope(true);old public.dg_capacity_overrides%ROWTYPE;BEGIN IF p_date IS NULL OR(p_override_capacity IS NOT NULL AND(p_override_capacity<0 OR p_override_capacity>999))THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_override';END IF;SELECT*INTO old FROM public.dg_capacity_overrides WHERE company_location=location AND override_date=p_date FOR UPDATE;IF p_override_capacity IS NULL THEN DELETE FROM public.dg_capacity_overrides WHERE company_location=location AND override_date=p_date;ELSE INSERT INTO public.dg_capacity_overrides(company_location,override_date,override_capacity,reason,created_by_user_id,updated_by_user_id)VALUES(location,p_date,p_override_capacity,NULLIF(pg_catalog.btrim(p_reason),''),actor,actor)ON CONFLICT(company_location,override_date)DO UPDATE SET override_capacity=EXCLUDED.override_capacity,reason=EXCLUDED.reason,revision=public.dg_capacity_overrides.revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=actor;END IF;INSERT INTO public.dg_capacity_exception_events(command_id,company_location,entity_type,entity_key,action_type,previous_values,new_values,actor_user_id)VALUES(p_command_id,location,'override',p_date::text,CASE WHEN p_override_capacity IS NULL THEN'clear'WHEN old.override_date IS NULL THEN'create'ELSE'edit'END,CASE WHEN old.override_date IS NULL THEN NULL ELSE pg_catalog.to_jsonb(old)END,CASE WHEN p_override_capacity IS NULL THEN NULL ELSE pg_catalog.jsonb_build_object('capacity',p_override_capacity,'reason',p_reason)END,actor);PERFORM public.dg_recalculate_capacity_exception_date(location,p_date);END$function$
;
CREATE FUNCTION public.save_capacity_staff_configuration(p_command_id uuid, p_staff_id uuid, p_expected_staff_revision bigint, p_display_name text, p_active boolean, p_effective_from date, p_capacity_role text, p_weekdays jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=auth.uid();v_location text:=public.dg_settings_scope(true);v_staff_id uuid:=COALESCE(p_staff_id,extensions.gen_random_uuid());v_version_id uuid:=extensions.gen_random_uuid();v_day jsonb;v_seen smallint[]:=ARRAY[]::smallint[];
BEGIN
 IF p_command_id IS NULL OR NULLIF(pg_catalog.btrim(p_display_name),'') IS NULL OR p_effective_from IS NULL OR p_capacity_role NOT IN('direct_production','support') OR pg_catalog.jsonb_typeof(p_weekdays)<>'array' OR pg_catalog.jsonb_array_length(p_weekdays)<>7 THEN RAISE EXCEPTION USING MESSAGE='manager.invalid_staff_configuration';END IF;
 IF p_staff_id IS NULL THEN INSERT INTO public.dg_capacity_staff(staff_id,company_location,display_name,active,created_by_user_id,updated_by_user_id)VALUES(v_staff_id,v_location,pg_catalog.btrim(p_display_name),p_active,v_actor,v_actor);
 ELSE UPDATE public.dg_capacity_staff SET display_name=pg_catalog.btrim(p_display_name),active=p_active,revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=v_actor WHERE staff_id=p_staff_id AND company_location=v_location AND revision=p_expected_staff_revision;IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='manager.stale_staff';END IF;END IF;
 IF EXISTS(SELECT 1 FROM public.dg_staff_capacity_versions v WHERE v.staff_id=v_staff_id AND v.effective_from=p_effective_from) THEN RAISE EXCEPTION USING MESSAGE='manager.effective_date_exists';END IF;
 INSERT INTO public.dg_staff_capacity_versions(capacity_version_id,staff_id,effective_from,capacity_role,created_by_user_id)VALUES(v_version_id,v_staff_id,p_effective_from,p_capacity_role,v_actor);
 FOR v_day IN SELECT value FROM pg_catalog.jsonb_array_elements(p_weekdays) LOOP
  IF (v_day->>'weekday')::smallint=ANY(v_seen) THEN RAISE EXCEPTION USING MESSAGE='manager.duplicate_weekday';END IF;v_seen:=pg_catalog.array_append(v_seen,(v_day->>'weekday')::smallint);
  INSERT INTO public.dg_staff_capacity_weekdays(capacity_version_id,capacity_role,weekday,scheduled_hours,productive_hours,away_impact_hours)VALUES(v_version_id,p_capacity_role,(v_day->>'weekday')::smallint,(v_day->>'scheduledHours')::numeric,CASE WHEN p_capacity_role='direct_production' THEN (v_day->>'capacityHours')::numeric ELSE NULL END,CASE WHEN p_capacity_role='support' THEN (v_day->>'capacityHours')::numeric ELSE NULL END);
 END LOOP;
 RETURN v_staff_id;
END $function$
;
CREATE FUNCTION public.save_company_workweek(p_command_id uuid, p_effective_from date, p_weekdays smallint[])
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=auth.uid();v_location text:=public.dg_settings_scope(true);v_id uuid:=extensions.gen_random_uuid();v_day smallint;
BEGIN
 IF p_command_id IS NULL OR p_effective_from IS NULL OR pg_catalog.cardinality(p_weekdays) NOT BETWEEN 1 AND 7 OR (SELECT pg_catalog.count(DISTINCT x) FROM pg_catalog.unnest(p_weekdays)x)<>pg_catalog.cardinality(p_weekdays) OR EXISTS(SELECT 1 FROM pg_catalog.unnest(p_weekdays)x WHERE x NOT BETWEEN 0 AND 6) THEN RAISE EXCEPTION USING MESSAGE='manager.invalid_workweek';END IF;
 IF EXISTS(SELECT 1 FROM public.dg_company_workweek_versions v WHERE v.company_location=v_location AND v.effective_from=p_effective_from) THEN RAISE EXCEPTION USING MESSAGE='manager.effective_date_exists';END IF;
 INSERT INTO public.dg_company_workweek_versions(workweek_version_id,company_location,effective_from,created_by_user_id)VALUES(v_id,v_location,p_effective_from,v_actor);
 FOREACH v_day IN ARRAY p_weekdays LOOP INSERT INTO public.dg_company_workweek_weekdays VALUES(v_id,v_day);END LOOP;RETURN v_id;
END $function$
;
CREATE FUNCTION public.save_special_day(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint, p_date date, p_title text, p_details text, p_staff jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE actor uuid:=auth.uid();location text:=public.dg_settings_scope(true);id uuid:=COALESCE(p_special_day_id,extensions.gen_random_uuid());old public.dg_special_days%ROWTYPE;entry jsonb;BEGIN IF p_command_id IS NULL OR p_date IS NULL OR NULLIF(pg_catalog.btrim(p_title),'')IS NULL OR pg_catalog.jsonb_typeof(p_staff)<>'array'THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_special_day';END IF;IF p_special_day_id IS NULL THEN INSERT INTO public.dg_special_days(special_day_id,company_location,special_date,title,details,created_by_user_id,updated_by_user_id)VALUES(id,location,p_date,pg_catalog.btrim(p_title),NULLIF(pg_catalog.btrim(p_details),''),actor,actor);ELSE SELECT*INTO old FROM public.dg_special_days WHERE special_day_id=id AND company_location=location AND deleted_at IS NULL FOR UPDATE;IF NOT FOUND OR old.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.stale_special_day';END IF;UPDATE public.dg_special_days SET special_date=p_date,title=pg_catalog.btrim(p_title),details=NULLIF(pg_catalog.btrim(p_details),''),revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=actor WHERE special_day_id=id;DELETE FROM public.dg_special_day_staff WHERE special_day_id=id;END IF;FOR entry IN SELECT value FROM pg_catalog.jsonb_array_elements(p_staff)LOOP IF NOT EXISTS(SELECT 1 FROM public.dg_capacity_staff s WHERE s.staff_id=(entry->>'staffId')::uuid AND s.company_location=location AND s.active)THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_staff';END IF;INSERT INTO public.dg_special_day_staff VALUES(id,(entry->>'staffId')::uuid,(entry->>'scheduledHours')::numeric,(entry->>'productiveHours')::numeric);END LOOP;INSERT INTO public.dg_capacity_exception_events(command_id,company_location,entity_type,entity_key,action_type,previous_values,new_values,actor_user_id)VALUES(p_command_id,location,'special_day',id::text,CASE WHEN p_special_day_id IS NULL THEN'create'ELSE'edit'END,CASE WHEN p_special_day_id IS NULL THEN NULL ELSE pg_catalog.to_jsonb(old)END,pg_catalog.jsonb_build_object('date',p_date,'title',p_title,'staff',p_staff),actor);IF p_special_day_id IS NOT NULL AND old.special_date<>p_date THEN PERFORM public.dg_recalculate_capacity_exception_date(location,old.special_date);END IF;PERFORM public.dg_recalculate_capacity_exception_date(location,p_date);RETURN id;END$function$
;
CREATE FUNCTION public.save_staff_away_period(p_command_id uuid, p_period_id uuid, p_expected_revision bigint, p_staff_id uuid, p_start_date date, p_end_date date, p_mode text, p_partial_drag_hours numeric, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=auth.uid();v_location text:=public.dg_staff_away_write_location(p_staff_id,p_period_id);v_period public.dg_staff_away_periods%ROWTYPE;v_before jsonb;v_id uuid:=COALESCE(p_period_id,extensions.gen_random_uuid());v_max_impact numeric;
BEGIN
  IF p_command_id IS NULL OR p_staff_id IS NULL OR p_start_date IS NULL OR p_end_date IS NULL OR p_end_date<p_start_date OR p_end_date-p_start_date>366 OR p_mode NOT IN('full_day','partial') THEN RAISE EXCEPTION USING MESSAGE='staff_away.invalid_request';END IF;
  IF EXISTS(SELECT 1 FROM public.dg_staff_away_events e WHERE e.command_id=p_command_id) THEN RETURN pg_catalog.jsonb_build_object('periodId',(SELECT e.period_id FROM public.dg_staff_away_events e WHERE e.command_id=p_command_id));END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_capacity_staff s WHERE s.staff_id=p_staff_id AND s.company_location=v_location AND (s.active OR s.staff_id=(SELECT a.staff_id FROM public.dg_staff_away_periods a WHERE a.period_id=p_period_id))) THEN RAISE EXCEPTION USING MESSAGE='staff_away.staff_unavailable';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('staff-away:'||p_staff_id::text,0));
  IF NOT EXISTS(SELECT 1 FROM pg_catalog.generate_series(p_start_date,p_end_date,'1 day'::interval) d WHERE public.dg_staff_away_is_working_day(v_location,d::date)) THEN RAISE EXCEPTION USING MESSAGE='staff_away.no_working_dates';END IF;
  IF EXISTS(SELECT 1 FROM public.dg_staff_away_periods a WHERE a.staff_id=p_staff_id AND a.company_location=v_location AND a.deleted_at IS NULL AND a.period_id IS DISTINCT FROM p_period_id AND a.start_date<=p_end_date AND a.end_date>=p_start_date) THEN RAISE EXCEPTION USING MESSAGE='staff_away.overlapping_period';END IF;
  IF p_mode='partial' THEN
    IF p_start_date<>p_end_date OR NOT public.dg_staff_away_is_working_day(v_location,p_start_date) THEN RAISE EXCEPTION USING MESSAGE='staff_away.partial_single_working_date';END IF;
    v_max_impact:=public.dg_staff_away_full_day_impact(p_staff_id,p_start_date);
    IF p_partial_drag_hours IS NULL OR p_partial_drag_hours<0 OR p_partial_drag_hours>v_max_impact THEN RAISE EXCEPTION USING MESSAGE='staff_away.partial_drag_excessive';END IF;
  ELSIF p_partial_drag_hours IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='staff_away.invalid_request';END IF;
  IF p_period_id IS NULL THEN
    INSERT INTO public.dg_staff_away_periods(period_id,company_location,staff_id,start_date,end_date,away_mode,partial_drag_hours,reason,created_by_user_id,updated_by_user_id)
    VALUES(v_id,v_location,p_staff_id,p_start_date,p_end_date,p_mode,p_partial_drag_hours,NULLIF(pg_catalog.btrim(p_reason),''),v_actor,v_actor) RETURNING * INTO v_period;
    INSERT INTO public.dg_staff_away_events(command_id,period_id,action_type,new_values,actor_user_id)VALUES(p_command_id,v_id,'create',pg_catalog.to_jsonb(v_period),v_actor);
    PERFORM public.dg_recalculate_staff_away_capacity(v_location,p_start_date,p_end_date);
  ELSE
    SELECT * INTO v_period FROM public.dg_staff_away_periods a WHERE a.period_id=p_period_id AND a.company_location=v_location AND a.deleted_at IS NULL FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='staff_away.not_found';END IF;
    IF v_period.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='staff_away.stale_period';END IF;
    v_before:=pg_catalog.to_jsonb(v_period);
    UPDATE public.dg_staff_away_periods SET staff_id=p_staff_id,start_date=p_start_date,end_date=p_end_date,away_mode=p_mode,
      partial_drag_hours=p_partial_drag_hours,reason=NULLIF(pg_catalog.btrim(p_reason),''),revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=v_actor
    WHERE period_id=p_period_id RETURNING * INTO v_period;
    INSERT INTO public.dg_staff_away_events(command_id,period_id,action_type,previous_values,new_values,actor_user_id)VALUES(p_command_id,p_period_id,'edit',v_before,pg_catalog.to_jsonb(v_period),v_actor);
    PERFORM public.dg_recalculate_staff_away_capacity(v_location,LEAST((v_before->>'start_date')::date,p_start_date),GREATEST((v_before->>'end_date')::date,p_end_date));
  END IF;
  RETURN pg_catalog.jsonb_build_object('periodId',v_period.period_id,'revision',v_period.revision,'startDate',v_period.start_date,'endDate',v_period.end_date);
END $function$
;
CREATE FUNCTION public.schedule_linked_fulfillment(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_job public.dg_native_jobs%ROWTYPE;v_item public.dg_calendar_items%ROWTYPE;v_portion uuid;v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();v_action text;
BEGIN
  IF p_command_id IS NULL OR p_linked_internal_job_id IS NULL OR p_item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND p.permission_key='jobs' AND p.access_level='use') THEN RAISE EXCEPTION USING MESSAGE='calendar_item.jobs_permission_required';END IF;
  SELECT * INTO v_job FROM public.dg_native_jobs j WHERE j.internal_job_id=p_linked_internal_job_id AND j.archived_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.job_not_found';END IF;
  IF (p_item_type='delivery' AND v_job.fulfillment_plan='Customer Pickup') OR (p_item_type='customer_pickup' AND v_job.fulfillment_plan='Delivery') THEN RAISE EXCEPTION USING MESSAGE='calendar_item.fulfillment_mismatch';END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_fulfillment_family:'||p_linked_internal_job_id::text||':'||COALESCE(public.dg_sales_order_family(v_job.biztrack_sales_order),v_job.biztrack_sales_order),0));
  SELECT p.portion_id INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.linked_internal_job_id=p_linked_internal_job_id AND p.sales_order=v_job.biztrack_sales_order FOR UPDATE;
  IF v_portion IS NOT NULL THEN SELECT i.* INTO v_item FROM public.dg_calendar_item_orders m JOIN public.dg_calendar_items i ON i.item_id=m.item_id WHERE m.portion_id=v_portion AND i.deleted_at IS NULL AND i.completed_at IS NULL ORDER BY i.updated_at DESC LIMIT 1 FOR UPDATE;END IF;
  IF v_item.item_id IS NULL THEN SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=p_linked_internal_job_id AND i.item_type=p_item_type AND i.deleted_at IS NULL AND i.completed_at IS NULL ORDER BY i.updated_at DESC LIMIT 1 FOR UPDATE;END IF;
  IF v_item.item_id IS NOT NULL AND v_item.item_type<>p_item_type THEN RAISE EXCEPTION USING MESSAGE='calendar_item.fulfillment_mismatch';END IF;
  IF v_item.item_id IS NOT NULL THEN UPDATE public.dg_calendar_items i SET deleted_at=v_now,revision=i.revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE i.item_id<>v_item.item_id AND i.linked_internal_job_id=p_linked_internal_job_id AND i.item_type=p_item_type AND i.deleted_at IS NULL AND i.completed_at IS NULL AND NOT EXISTS(SELECT 1 FROM public.dg_calendar_item_orders m WHERE m.item_id=i.item_id);END IF;
  IF v_item.item_id IS NULL THEN
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));v_order:=public.dg_fulfillment_day_order(p_scheduled_date,NULL);
    INSERT INTO public.dg_calendar_items(item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,timing,fulfillment_note,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
    VALUES(p_item_type,p_scheduled_date,p_linked_internal_job_id,public.dg_sales_order_family(v_job.biztrack_sales_order),COALESCE(NULLIF(pg_catalog.btrim(v_job.customer),''),v_job.visible_identifier),v_job.biztrack_sales_order,v_job.salesperson,NULLIF(pg_catalog.btrim(p_timing),''),COALESCE(NULLIF(pg_catalog.btrim(p_fulfillment_note),''),NULLIF(pg_catalog.btrim(v_job.notes),'')),v_order,v_now,v_now,v_actor,v_actor) RETURNING * INTO v_item;
    v_action:='create';
  ELSE
    IF v_item.scheduled_date IS DISTINCT FROM p_scheduled_date THEN PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));v_order:=public.dg_fulfillment_day_order(p_scheduled_date,v_item.item_id);ELSE v_order:=v_item.day_order;END IF;
    v_action:=CASE WHEN p_scheduled_date IS NULL THEN 'unschedule' WHEN v_item.scheduled_date IS NULL THEN 'schedule' ELSE 'reschedule' END;
    UPDATE public.dg_calendar_items SET linked_internal_job_id=p_linked_internal_job_id,scheduled_date=p_scheduled_date,day_order=v_order,timing=COALESCE(NULLIF(pg_catalog.btrim(p_timing),''),timing),fulfillment_note=COALESCE(NULLIF(pg_catalog.btrim(p_fulfillment_note),''),fulfillment_note),revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=v_item.item_id;
  END IF;
  UPDATE public.dg_native_jobs SET fulfillment_plan=CASE p_item_type WHEN 'delivery' THEN 'Delivery' ELSE 'Customer Pickup' END,delivery_date=CASE WHEN p_item_type='delivery' THEN p_scheduled_date ELSE NULL END,customer_pickup_date=CASE WHEN p_item_type='customer_pickup' THEN p_scheduled_date ELSE NULL END,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE internal_job_id=p_linked_internal_job_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail) VALUES(p_command_id,v_item.item_id,v_action,v_item.scheduled_date,p_scheduled_date,v_item.day_order,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('source','quick_add','reused',v_action<>'create'));
  RETURN pg_catalog.jsonb_build_object('record_kind','calendar_item','item_id',v_item.item_id,'scheduled_date',p_scheduled_date,'day_order',v_order,'reused',v_action<>'create');
END;$function$
;
CREATE FUNCTION public.search_calendar_linkable_jobs(p_query text, p_item_type text, p_limit integer DEFAULT 20)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE v_actor uuid:=auth.uid();v_query text:=pg_catalog.btrim(p_query);v_limit integer:=COALESCE(p_limit,20);v_result jsonb;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE='native_job.authentication_required';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_profiles p WHERE p.user_id=v_actor AND p.active=true) THEN RAISE EXCEPTION USING MESSAGE='native_job.active_profile_required';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions p WHERE p.user_id=v_actor AND ((p.permission_key='jobs' AND p.access_level IN('view','use')) OR (p.permission_key='calendar' AND p.access_level='use'))) THEN RAISE EXCEPTION USING MESSAGE='native_job.permission_required';END IF;
  IF v_query='' OR p_item_type NOT IN('production','delivery','customer_pickup','note') OR v_limit<1 OR v_limit>50 THEN RAISE EXCEPTION USING MESSAGE='native_job.validation_failed';END IF;
  SELECT COALESCE(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(candidate) ORDER BY candidate.updated_at DESC,candidate.internal_job_id DESC),'[]'::jsonb) INTO v_result FROM(
    SELECT j.internal_job_id,j.customer,j.biztrack_sales_order,j.door_go_reference,j.visible_identifier,j.salesperson,j.fulfillment_plan,j.revision,j.updated_at
    FROM public.dg_native_jobs j
    WHERE j.archived_at IS NULL AND j.origin IN('native','legacy_transfer')
      AND (j.customer ILIKE '%'||v_query||'%' OR j.biztrack_sales_order ILIKE '%'||v_query||'%' OR j.door_go_reference ILIKE '%'||v_query||'%' OR j.visible_identifier ILIKE '%'||v_query||'%')
      AND (p_item_type IN('production','note') OR (p_item_type='delivery' AND (j.fulfillment_plan IS NULL OR j.fulfillment_plan='Delivery')) OR (p_item_type='customer_pickup' AND (j.fulfillment_plan IS NULL OR j.fulfillment_plan='Customer Pickup')))
    ORDER BY j.updated_at DESC,j.internal_job_id DESC LIMIT v_limit
  )candidate;
  RETURN v_result;
END;
END;
$function$
;
CREATE FUNCTION public.set_calendar_item_completion(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_completed boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false); v_item public.dg_calendar_items%ROWTYPE; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.not_found'; END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='calendar_item.stale_item'; END IF;
  IF (v_item.completed_at IS NOT NULL)=p_completed THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request'; END IF;
  UPDATE public.dg_calendar_items SET completed_at=CASE WHEN p_completed THEN v_now ELSE NULL END,completed_by_user_id=CASE WHEN p_completed THEN v_actor ELSE NULL END,
    revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at)
  VALUES(p_command_id,p_item_id,CASE WHEN p_completed THEN 'complete' ELSE 'reopen' END,v_item.scheduled_date,v_item.scheduled_date,v_item.day_order,v_item.day_order,v_actor,v_now);
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'completed_at',CASE WHEN p_completed THEN v_now ELSE NULL END,'revision',v_item.revision+1);
END; $function$
;
CREATE FUNCTION public.set_fulfillment_included_orders(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_orders text[], p_confirm_reassignment boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_family text;v_job_id uuid;v_requested text[];v_conflicts jsonb;v_now timestamptz:=pg_catalog.clock_timestamp();v_reopened boolean:=false;
BEGIN
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.deleted_at IS NULL AND i.item_type IN('delivery','customer_pickup') FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.item_not_found';END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='fulfillment.stale_item';END IF;
  v_family:=v_item.order_family_key;SELECT p.linked_internal_job_id INTO v_job_id FROM public.dg_calendar_item_orders m JOIN public.dg_fulfillment_order_portions p ON p.portion_id=m.portion_id WHERE m.item_id=p_item_id LIMIT 1;
  IF v_job_id IS NULL THEN v_job_id:=v_item.linked_internal_job_id;END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_fulfillment_family:'||v_job_id::text||':'||v_family,0));
  SELECT COALESCE(pg_catalog.array_agg(DISTINCT x ORDER BY x),ARRAY[]::text[]) INTO v_requested FROM pg_catalog.unnest(COALESCE(p_sales_orders,ARRAY[]::text[]))x;
  IF EXISTS(SELECT 1 FROM pg_catalog.unnest(v_requested)x LEFT JOIN public.dg_fulfillment_order_portions p ON p.linked_internal_job_id=v_job_id AND p.family_key=v_family AND p.sales_order=x WHERE p.portion_id IS NULL) THEN RAISE EXCEPTION USING MESSAGE='fulfillment.unknown_order';END IF;
  SELECT COALESCE(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('sales_order',p.sales_order,'item_id',other.item_id,'item_type',i.item_type,'scheduled_date',i.scheduled_date)),'[]'::jsonb) INTO v_conflicts
  FROM public.dg_fulfillment_order_portions p JOIN public.dg_calendar_item_orders other ON other.portion_id=p.portion_id JOIN public.dg_calendar_items i ON i.item_id=other.item_id
  WHERE p.linked_internal_job_id=v_job_id AND p.sales_order=ANY(v_requested) AND other.item_id<>p_item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL;
  IF pg_catalog.jsonb_array_length(v_conflicts)>0 AND NOT p_confirm_reassignment THEN RETURN pg_catalog.jsonb_build_object('confirmation_required',true,'conflicts',v_conflicts);END IF;
  DELETE FROM public.dg_calendar_item_orders m USING public.dg_fulfillment_order_portions p WHERE m.portion_id=p.portion_id AND m.item_id<>p_item_id AND p.linked_internal_job_id=v_job_id AND p.sales_order=ANY(v_requested) AND EXISTS(SELECT 1 FROM public.dg_calendar_items i WHERE i.item_id=m.item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL);
  DELETE FROM public.dg_calendar_item_orders m USING public.dg_fulfillment_order_portions p WHERE m.portion_id=p.portion_id AND m.item_id=p_item_id AND NOT(p.sales_order=ANY(v_requested));
  INSERT INTO public.dg_calendar_item_orders(item_id,portion_id,attached_at,attached_by_user_id) SELECT p_item_id,p.portion_id,v_now,v_actor FROM public.dg_fulfillment_order_portions p WHERE p.linked_internal_job_id=v_job_id AND p.sales_order=ANY(v_requested) ON CONFLICT DO NOTHING;
  IF v_item.completed_at IS NOT NULL AND pg_catalog.cardinality(v_requested)=0 THEN v_reopened:=true;END IF;
  UPDATE public.dg_calendar_items SET completed_at=CASE WHEN v_reopened THEN NULL ELSE completed_at END,completed_by_user_id=CASE WHEN v_reopened THEN NULL ELSE completed_by_user_id END,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail) VALUES(p_command_id,p_item_id,CASE WHEN v_reopened THEN 'reopen' ELSE 'reorder' END,v_item.scheduled_date,v_item.scheduled_date,v_item.day_order,v_item.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('included_orders',v_requested,'reassigned',v_conflicts));
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'revision',v_item.revision+1,'included_orders',v_requested,'reopened',v_reopened,'conflicts',v_conflicts);
END;$function$
;
CREATE FUNCTION public.set_fulfillment_item_type(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_item_type text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_portion public.dg_fulfillment_order_portions%ROWTYPE;v_primary text;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_item_type NOT IN('delivery','customer_pickup') THEN RAISE EXCEPTION USING MESSAGE='fulfillment.invalid_request';END IF;
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.current_portion_id IS NOT NULL AND i.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.item_not_found';END IF;
  IF v_item.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='fulfillment.completed_item';END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='fulfillment.stale_item';END IF;
  SELECT * INTO v_portion FROM public.dg_fulfillment_order_portions p WHERE p.portion_id=v_item.current_portion_id AND p.deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.unknown_order';END IF;
  SELECT j.biztrack_sales_order INTO v_primary FROM public.dg_native_jobs j WHERE j.internal_job_id=v_portion.linked_internal_job_id;
  IF v_item.item_type IS DISTINCT FROM p_item_type THEN UPDATE public.dg_calendar_items SET item_type=p_item_type,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;END IF;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail)VALUES(p_command_id,p_item_id,'reschedule',v_item.scheduled_date,v_item.scheduled_date,v_item.day_order,v_item.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('source','type_change','from_type',v_item.item_type,'to_type',p_item_type,'sales_order',v_portion.sales_order));
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'item_type',p_item_type,'revision',v_item.revision+CASE WHEN v_item.item_type IS DISTINCT FROM p_item_type THEN 1 ELSE 0 END,'primary_order',v_portion.sales_order=v_primary);
END;$function$
;
CREATE FUNCTION public.set_fulfillment_order_dispositions(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_send_sales_orders text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_all text[];v_send text[];v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.item_id=p_item_id AND i.deleted_at IS NULL AND i.completed_at IS NULL AND i.item_type IN('delivery','customer_pickup') FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='fulfillment.item_not_found';END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='fulfillment.stale_item';END IF;
  SELECT COALESCE(pg_catalog.array_agg(p.sales_order ORDER BY p.sales_order),ARRAY[]::text[]) INTO v_all FROM public.dg_calendar_item_orders m JOIN public.dg_fulfillment_order_portions p ON p.portion_id=m.portion_id WHERE m.item_id=p_item_id AND p.deleted_at IS NULL;
  SELECT COALESCE(pg_catalog.array_agg(DISTINCT x ORDER BY x),ARRAY[]::text[]) INTO v_send FROM pg_catalog.unnest(COALESCE(p_send_sales_orders,ARRAY[]::text[]))x;
  IF NOT(v_all @> v_send) THEN RAISE EXCEPTION USING MESSAGE='fulfillment.unknown_order';END IF;
  UPDATE public.dg_calendar_item_orders m SET send_on_completion=(p.sales_order=ANY(v_send)),attached_at=v_now,attached_by_user_id=v_actor FROM public.dg_fulfillment_order_portions p WHERE m.item_id=p_item_id AND m.portion_id=p.portion_id AND p.deleted_at IS NULL;
  UPDATE public.dg_calendar_items SET revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail)VALUES(p_command_id,p_item_id,'reorder',v_item.scheduled_date,v_item.scheduled_date,v_item.day_order,v_item.day_order,v_actor,v_now,pg_catalog.jsonb_build_object('send_orders',v_send,'dont_send_orders',(SELECT COALESCE(pg_catalog.jsonb_agg(x),'[]'::jsonb) FROM pg_catalog.unnest(v_all)x WHERE NOT(x=ANY(v_send)))));
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'revision',v_item.revision+1,'send_orders',v_send);
END;$function$
;
CREATE FUNCTION public.set_regional_holiday_enabled(p_command_id uuid, p_year integer, p_holiday_key text, p_enabled boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$DECLARE actor uuid:=auth.uid();location text:=public.dg_settings_scope(true);region text;holiday_date date;BEGIN SELECT COALESCE(s.region_code,'CA-BC')INTO region FROM public.dg_company_calendar_settings s WHERE s.company_location=location;SELECT h.holiday_date INTO holiday_date FROM public.dg_regional_holiday_candidates(COALESCE(region,'CA-BC'),p_year)h WHERE h.holiday_key=p_holiday_key;IF holiday_date IS NULL THEN RAISE EXCEPTION USING MESSAGE='capacity_exception.invalid_holiday';END IF;INSERT INTO public.dg_regional_holiday_settings VALUES(location,p_year,p_holiday_key,p_enabled,pg_catalog.clock_timestamp(),actor)ON CONFLICT(company_location,holiday_year,holiday_key)DO UPDATE SET enabled=EXCLUDED.enabled,updated_at=EXCLUDED.updated_at,updated_by_user_id=EXCLUDED.updated_by_user_id;INSERT INTO public.dg_capacity_exception_events(command_id,company_location,entity_type,entity_key,action_type,new_values,actor_user_id)VALUES(p_command_id,location,'holiday',p_year||':'||p_holiday_key,'toggle',pg_catalog.jsonb_build_object('enabled',p_enabled),actor);PERFORM public.dg_recalculate_capacity_exception_date(location,holiday_date);END$function$
;
CREATE FUNCTION public.sync_calendar_fulfillment_to_native_job()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF NEW.linked_internal_job_id IS NULL OR NEW.item_type NOT IN('delivery','customer_pickup') OR NEW.completed_at IS NOT NULL OR NEW.deleted_at IS NOT NULL THEN RETURN NEW;END IF;
  IF TG_OP='UPDATE' AND NEW.item_type IS NOT DISTINCT FROM OLD.item_type AND NEW.scheduled_date IS NOT DISTINCT FROM OLD.scheduled_date THEN RETURN NEW;END IF;
  UPDATE public.dg_native_jobs SET fulfillment_plan=CASE NEW.item_type WHEN 'delivery' THEN 'Delivery' ELSE 'Customer Pickup' END,
    delivery_date=CASE WHEN NEW.item_type='delivery' THEN NEW.scheduled_date ELSE NULL END,customer_pickup_date=CASE WHEN NEW.item_type='customer_pickup' THEN NEW.scheduled_date ELSE NULL END,
    revision=revision+1,updated_at=v_now,updated_by_user_id=COALESCE(auth.uid(),NEW.updated_by_user_id) WHERE internal_job_id=NEW.linked_internal_job_id;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.sync_native_job_calendar_obligations()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=COALESCE(auth.uid(),NEW.updated_by_user_id);v_now timestamptz:=pg_catalog.clock_timestamp();v_order bigint;v_booking public.dg_production_bookings%ROWTYPE;
  v_item public.dg_calendar_items%ROWTYPE;v_date date;v_type text;v_event uuid;
BEGIN
  -- A positive-hours Job first becomes a Production obligation when Shop Date is set. Once present, clearing the date keeps it in Needs Attention.
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.linked_internal_job_id=NEW.internal_job_id AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
    AND b.board_visible IS DISTINCT FROM false ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
  IF NOT FOUND THEN
    SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.job_id=NEW.visible_identifier AND b.booking_kind='production'
      AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
      AND b.board_visible IS DISTINCT FROM false ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
    IF FOUND THEN UPDATE public.dg_production_bookings SET linked_internal_job_id=NEW.internal_job_id WHERE booking_id=v_booking.booking_id;END IF;
  END IF;
  IF FOUND THEN
    IF public.parse_production_booking_date(v_booking.production_date) IS DISTINCT FROM NEW.shop_date THEN
      PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(NEW.shop_date::text,'needs_attention'),0));
      SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM NEW.shop_date AND b.booking_id<>v_booking.booking_id UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM NEW.shop_date AND i.deleted_at IS NULL)x;
      v_event:=extensions.gen_random_uuid();
      UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,title=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),title),production_date=NEW.shop_date::text,
        shop_hours=NEW.shop_hours,salesperson=NEW.salesperson,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;
      INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
      VALUES(v_event,v_event,v_booking.booking_id,public.parse_production_booking_date(v_booking.production_date),NEW.shop_date,NEW.shop_hours,v_actor,'DoorGo Jobs',v_now,v_booking.updated_at,true,'doorgo_native',v_now,CASE WHEN NEW.shop_date IS NULL THEN 'unschedule' WHEN v_booking.production_date IS NULL THEN 'schedule' ELSE 'reschedule' END,NULL,false,false);
    ELSE UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,title=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),title),shop_hours=NEW.shop_hours,salesperson=NEW.salesperson,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;END IF;
  ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0 THEN
    INSERT INTO public.dg_production_bookings(booking_id,job_id,title,production_date,shop_hours,salesperson,status,source,created_at,updated_at,raw_booking,schedule_status,booking_kind,board_visible,all_day,calendar_sync_state,locked,created_by,updated_by,source_system,linked_internal_job_id)
    VALUES('native-'||extensions.gen_random_uuid()::text,NEW.visible_identifier,COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.shop_date::text,NEW.shop_hours,NEW.salesperson,'active','DoorGo Jobs',v_now,v_now,'{}'::jsonb,'confirmed','production',true,true,'native',false,v_actor::text,v_actor::text,'doorgo_native',NEW.internal_job_id);
  END IF;

  IF NEW.fulfillment_plan IN ('Delivery','Customer Pickup') THEN
    v_type:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN 'delivery' ELSE 'customer_pickup' END;
    v_date:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN NEW.delivery_date ELSE NEW.customer_pickup_date END;
    SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=NEW.internal_job_id AND i.item_type IN('delivery','customer_pickup') AND i.deleted_at IS NULL AND i.completed_at IS NULL ORDER BY i.updated_at DESC LIMIT 1 FOR UPDATE;
    IF FOUND THEN
      IF v_item.scheduled_date IS DISTINCT FROM v_date THEN
        PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
        SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL AND i.item_id<>v_item.item_id)x;
      ELSE v_order:=v_item.day_order;END IF;
      IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date OR v_item.customer_name IS DISTINCT FROM COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),v_item.customer_name) OR v_item.sales_order IS DISTINCT FROM NEW.biztrack_sales_order OR v_item.salesperson IS DISTINCT FROM NEW.salesperson THEN
        UPDATE public.dg_calendar_items SET item_type=v_type,scheduled_date=v_date,day_order=v_order,customer_name=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),customer_name),sales_order=NEW.biztrack_sales_order,salesperson=NEW.salesperson,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=v_item.item_id;
      END IF;
      IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date THEN v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail) VALUES(v_event,v_item.item_id,CASE WHEN v_date IS NULL THEN 'unschedule' WHEN v_item.scheduled_date IS NULL THEN 'schedule' ELSE 'reschedule' END,v_item.scheduled_date,v_date,v_item.day_order,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('from_type',v_item.item_type,'to_type',v_type,'source','native_job'));END IF;
    ELSE
      PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
      SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL)x;
      INSERT INTO public.dg_calendar_items(item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
      VALUES(v_type,v_date,NEW.internal_job_id,COALESCE(NEW.biztrack_sales_order,NEW.visible_identifier),COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.biztrack_sales_order,NEW.salesperson,v_order,v_now,v_now,v_actor,v_actor) RETURNING * INTO v_item;
      v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at,detail) VALUES(v_event,v_item.item_id,'create',v_date,v_order,v_actor,v_now,'{"source":"native_job"}'::jsonb);
    END IF;
  END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.sync_native_job_fulfillment_obligation()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=COALESCE(auth.uid(),NEW.updated_by_user_id);v_type text;v_date date;v_item public.dg_calendar_items%ROWTYPE;v_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();v_event uuid;
BEGIN
  IF NEW.fulfillment_plan IS NULL OR NEW.fulfillment_plan NOT IN('Delivery','Customer Pickup') THEN RETURN NEW;END IF;
  v_type:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN 'delivery' ELSE 'customer_pickup' END;
  v_date:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN NEW.delivery_date ELSE NEW.customer_pickup_date END;
  SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=NEW.internal_job_id AND i.item_type IN('delivery','customer_pickup') AND i.deleted_at IS NULL AND i.completed_at IS NULL ORDER BY i.updated_at DESC LIMIT 1 FOR UPDATE;
  IF FOUND THEN
    IF v_item.scheduled_date IS DISTINCT FROM v_date THEN PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));v_order:=public.dg_fulfillment_day_order(v_date,v_item.item_id);ELSE v_order:=v_item.day_order;END IF;
    IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date OR v_item.customer_name IS DISTINCT FROM COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),v_item.customer_name) OR v_item.sales_order IS DISTINCT FROM NEW.biztrack_sales_order OR v_item.salesperson IS DISTINCT FROM NEW.salesperson THEN
      UPDATE public.dg_calendar_items SET item_type=v_type,scheduled_date=v_date,day_order=v_order,customer_name=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),customer_name),sales_order=NEW.biztrack_sales_order,salesperson=NEW.salesperson,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=v_item.item_id;
    END IF;
    IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date THEN v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail)VALUES(v_event,v_item.item_id,CASE WHEN v_date IS NULL THEN 'unschedule' WHEN v_item.scheduled_date IS NULL THEN 'schedule' ELSE 'reschedule' END,v_item.scheduled_date,v_date,v_item.day_order,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('from_type',v_item.item_type,'to_type',v_type,'source','native_job_fulfillment'));END IF;
  ELSE
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));v_order:=public.dg_fulfillment_day_order(v_date,NULL);
    INSERT INTO public.dg_calendar_items(item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
    VALUES(v_type,v_date,NEW.internal_job_id,public.dg_sales_order_family(NEW.biztrack_sales_order),COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.biztrack_sales_order,NEW.salesperson,v_order,v_now,v_now,v_actor,v_actor) RETURNING * INTO v_item;
    v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at,detail)VALUES(v_event,v_item.item_id,'create',v_date,v_order,v_actor,v_now,'{"source":"native_job_fulfillment"}'::jsonb);
  END IF;
  RETURN NEW;
END;$function$
;
CREATE FUNCTION public.sync_native_job_shop_date_to_production()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_booking public.dg_production_bookings%ROWTYPE;v_actor uuid:=auth.uid();v_now timestamptz:=pg_catalog.clock_timestamp();v_order bigint;v_move uuid:=extensions.gen_random_uuid();v_name text;
BEGIN
  IF NEW.shop_date IS NOT DISTINCT FROM OLD.shop_date THEN RETURN NEW;END IF;
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.job_id IN(OLD.visible_identifier,NEW.visible_identifier) AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
  IF NOT FOUND OR public.parse_production_booking_date(v_booking.production_date) IS NOT DISTINCT FROM NEW.shop_date THEN RETURN NEW;END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(NEW.shop_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM NEW.shop_date AND b.booking_id<>v_booking.booking_id UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM NEW.shop_date AND i.deleted_at IS NULL)x;
  SELECT COALESCE(NULLIF(pg_catalog.btrim(p.display_name),''),'DoorGo') INTO v_name FROM public.dg_user_profiles p WHERE p.user_id=v_actor;
  UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,production_date=CASE WHEN NEW.shop_date IS NULL THEN NULL ELSE NEW.shop_date::text END,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;
  INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
  VALUES(v_move,v_move,v_booking.booking_id,public.parse_production_booking_date(v_booking.production_date),NEW.shop_date,v_booking.shop_hours,v_actor,COALESCE(v_name,'DoorGo'),v_now,v_booking.updated_at,true,'doorgo_native',v_now,CASE WHEN NEW.shop_date IS NULL THEN 'unschedule' WHEN v_booking.production_date IS NULL THEN 'schedule' ELSE 'reschedule' END,NULL,false,false);
  RETURN NEW;
END; $function$
;
CREATE FUNCTION public.update_calendar_note(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_title text, p_details text, p_linked_internal_job_id uuid, p_salesperson text, p_scheduled_date date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=public.dg_calendar_require_use(false);v_item public.dg_calendar_items%ROWTYPE;v_job public.dg_native_jobs%ROWTYPE;
  v_title text:=NULLIF(pg_catalog.btrim(p_title),'');v_order bigint;v_from_date date;v_from_order bigint;v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
  IF p_command_id IS NULL OR p_item_id IS NULL OR p_expected_revision IS NULL OR v_title IS NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.invalid_request';END IF;
  IF EXISTS(SELECT 1 FROM public.dg_calendar_item_events WHERE command_id=p_command_id) THEN RETURN pg_catalog.jsonb_build_object('item_id',p_item_id);END IF;
  SELECT * INTO v_item FROM public.dg_calendar_items WHERE item_id=p_item_id AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND OR v_item.item_type<>'note' THEN RAISE EXCEPTION USING MESSAGE='calendar_item.not_found';END IF;
  IF v_item.revision<>p_expected_revision THEN RAISE EXCEPTION USING MESSAGE='calendar_item.stale_item';END IF;
  IF v_item.completed_at IS NOT NULL THEN RAISE EXCEPTION USING MESSAGE='calendar_item.completed_item';END IF;
  v_from_date:=v_item.scheduled_date;v_from_order:=v_item.day_order;
  IF p_linked_internal_job_id IS NOT NULL THEN
    SELECT * INTO v_job FROM public.dg_native_jobs WHERE internal_job_id=p_linked_internal_job_id AND archived_at IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE='calendar_item.job_not_found';END IF;
  END IF;
  IF v_item.scheduled_date IS DISTINCT FROM p_scheduled_date THEN
    PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(p_scheduled_date::text,'needs_attention'),0));
    SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM (
      SELECT day_order FROM public.dg_production_bookings WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM p_scheduled_date AND deleted_at IS NULL AND cancelled_at IS NULL
      UNION ALL SELECT day_order FROM public.dg_calendar_items WHERE scheduled_date IS NOT DISTINCT FROM p_scheduled_date AND deleted_at IS NULL AND item_id<>p_item_id
    )x;
  ELSE v_order:=v_item.day_order;END IF;
  UPDATE public.dg_calendar_items SET title=v_title,customer_name=v_title,details=NULLIF(pg_catalog.btrim(p_details),''),linked_internal_job_id=p_linked_internal_job_id,
    sales_order=CASE WHEN p_linked_internal_job_id IS NULL THEN NULL ELSE v_job.biztrack_sales_order END,
    salesperson=NULLIF(pg_catalog.btrim(p_salesperson),''),
    scheduled_date=p_scheduled_date,day_order=v_order,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=p_item_id RETURNING * INTO v_item;
  INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at)
    VALUES(p_command_id,p_item_id,'edit',v_from_date,p_scheduled_date,v_from_order,v_order,v_actor,v_now);
  RETURN pg_catalog.jsonb_build_object('item_id',p_item_id,'revision',v_item.revision);
END;$function$
;
CREATE FUNCTION public.validate_production_flow_checkpoint_links()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  prior_checkpoint public.dg_production_flow_checkpoints%ROWTYPE;
  next_checkpoint public.dg_production_flow_checkpoints%ROWTYPE;
BEGIN
  IF NEW.supersedes_checkpoint_id IS NOT NULL THEN
    SELECT *
      INTO prior_checkpoint
      FROM public.dg_production_flow_checkpoints
      WHERE checkpoint_id = NEW.supersedes_checkpoint_id;

    IF prior_checkpoint.checkpoint_id IS NULL
      OR prior_checkpoint.checkpoint_series_id IS DISTINCT FROM NEW.checkpoint_series_id
      OR prior_checkpoint.production_date IS DISTINCT FROM NEW.production_date
      OR NEW.revision_number <> prior_checkpoint.revision_number + 1
      OR prior_checkpoint.superseded_by_checkpoint_id IS DISTINCT FROM NEW.checkpoint_id
    THEN
      RAISE EXCEPTION 'A superseded checkpoint link must be reciprocal, adjacent, and in the same series and production date';
    END IF;
  END IF;

  IF NEW.superseded_by_checkpoint_id IS NOT NULL THEN
    SELECT *
      INTO next_checkpoint
      FROM public.dg_production_flow_checkpoints
      WHERE checkpoint_id = NEW.superseded_by_checkpoint_id;

    IF next_checkpoint.checkpoint_id IS NULL
      OR next_checkpoint.checkpoint_series_id IS DISTINCT FROM NEW.checkpoint_series_id
      OR next_checkpoint.production_date IS DISTINCT FROM NEW.production_date
      OR next_checkpoint.revision_number <> NEW.revision_number + 1
      OR next_checkpoint.supersedes_checkpoint_id IS DISTINCT FROM NEW.checkpoint_id
    THEN
      RAISE EXCEPTION 'A successor checkpoint link must be reciprocal, adjacent, and in the same series and production date';
    END IF;
  END IF;

  RETURN NEW;
END;
$function$
;
CREATE FUNCTION public.validate_production_status_event_supersession()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
DECLARE
  superseded_booking_id text;
BEGIN
  IF NEW.supersedes_event_id IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT booking_id
    INTO superseded_booking_id
    FROM public.dg_production_status_events
    WHERE event_id = NEW.supersedes_event_id;

  IF superseded_booking_id IS NULL OR superseded_booking_id IS DISTINCT FROM NEW.booking_id THEN
    RAISE EXCEPTION 'A production status event may supersede only an event for the same booking';
  END IF;

  RETURN NEW;
END;
$function$
;
CREATE FUNCTION public.void_production_flow_checkpoint(p_void_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_note text)
 RETURNS dg_production_flow_checkpoints
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  PERFORM public.dg_require_business_access();

DECLARE
  v_actor uuid := auth.uid(); v_profile public.dg_user_profiles%ROWTYPE;
  v_today date := (pg_catalog.clock_timestamp() AT TIME ZONE 'America/Vancouver')::date;
  v_note text := NULLIF(pg_catalog.btrim(p_note), '');
  v_existing public.dg_production_flow_checkpoints%ROWTYPE; v_current public.dg_production_flow_checkpoints%ROWTYPE; v_prior public.dg_production_flow_checkpoints%ROWTYPE; v_result public.dg_production_flow_checkpoints%ROWTYPE;
  v_series_count bigint; v_row_count bigint; v_min_revision integer; v_max_revision integer;
BEGIN
  IF v_actor IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.authentication_required'; END IF;
  SELECT * INTO v_profile FROM public.dg_user_profiles AS p WHERE p.user_id = v_actor;
  IF NOT FOUND OR NOT v_profile.active THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.active_profile_required'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.dg_user_permissions AS p WHERE p.user_id = v_actor AND p.permission_key = 'production_checkpoints' AND p.access_level = 'use') THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.permission_required'; END IF;
  IF p_void_checkpoint_id IS NULL OR p_expected_checkpoint_id IS NULL OR p_expected_revision_number IS NULL OR p_production_date IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.invalid_request'; END IF;
  IF p_production_date > v_today THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.future_date_not_allowed'; END IF;
  IF v_note IS NULL THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_required'; END IF;
  IF pg_catalog.length(v_note) > 500 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.note_too_long'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint_command:' || p_void_checkpoint_id::text, 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_production_flow_checkpoint:' || p_production_date::text, 0));
  SELECT * INTO v_existing FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = p_void_checkpoint_id;
  IF FOUND THEN
    SELECT * INTO v_prior FROM public.dg_production_flow_checkpoints AS c WHERE c.checkpoint_id = v_existing.supersedes_checkpoint_id;
    IF v_existing.recorded_by_user_id IS DISTINCT FROM v_actor OR v_existing.production_date IS DISTINCT FROM p_production_date
      OR v_existing.supersedes_checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_existing.revision_number IS DISTINCT FROM p_expected_revision_number + 1
      OR v_existing.note IS DISTINCT FROM v_note OR v_existing.confirmed_at IS NOT NULL OR NOT FOUND
      OR v_prior.revision_number IS DISTINCT FROM p_expected_revision_number
      OR v_existing.opening_carry_hours IS DISTINCT FROM v_prior.opening_carry_hours
      OR v_existing.calculated_opening_carry_snapshot IS DISTINCT FROM v_prior.calculated_opening_carry_snapshot
      OR v_existing.adjustment_hours_snapshot IS DISTINCT FROM v_prior.adjustment_hours_snapshot
      OR v_existing.calculation_version IS DISTINCT FROM v_prior.calculation_version
    THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.command_uuid_collision'; END IF;
    RETURN v_existing;
  END IF;
  SELECT count(DISTINCT c.checkpoint_series_id), count(*), min(c.revision_number), max(c.revision_number)
    INTO v_series_count, v_row_count, v_min_revision, v_max_revision
    FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date;
  IF v_row_count = 0 THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_series_count <> 1 OR v_min_revision <> 1 OR v_row_count <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  SELECT * INTO v_current FROM public.dg_production_flow_checkpoints AS c WHERE c.production_date = p_production_date AND c.checkpoint_status = 'confirmed' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.not_found'; END IF;
  IF v_current.revision_number <> v_max_revision THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.inconsistent_history'; END IF;
  IF v_current.checkpoint_id IS DISTINCT FROM p_expected_checkpoint_id OR v_current.revision_number IS DISTINCT FROM p_expected_revision_number THEN RAISE EXCEPTION USING MESSAGE = 'checkpoint.stale_revision'; END IF;
  UPDATE public.dg_production_flow_checkpoints AS c SET checkpoint_status = 'superseded', superseded_by_checkpoint_id = p_void_checkpoint_id WHERE c.checkpoint_id = v_current.checkpoint_id;
  INSERT INTO public.dg_production_flow_checkpoints (checkpoint_id, checkpoint_series_id, production_date, opening_carry_hours, checkpoint_status, revision_number, supersedes_checkpoint_id, calculated_opening_carry_snapshot, adjustment_hours_snapshot, calculation_version, note, recorded_by_user_id, actor_type, confirmed_at, confirmed_by_user_id, source_system)
  VALUES (p_void_checkpoint_id, v_current.checkpoint_series_id, p_production_date, v_current.opening_carry_hours, 'voided', v_current.revision_number + 1, v_current.checkpoint_id, v_current.calculated_opening_carry_snapshot, v_current.adjustment_hours_snapshot, v_current.calculation_version, v_note, v_actor, 'office_user', NULL, NULL, 'doorgo_office') RETURNING * INTO v_result;
  RETURN v_result;
END;
END;
$function$
;
ALTER TABLE public."dg_administration_guard" ADD CONSTRAINT "dg_administration_guard_pkey" PRIMARY KEY (singleton);
ALTER TABLE public."dg_administration_guard" ADD CONSTRAINT "dg_administration_guard_singleton_check" CHECK (singleton);
ALTER TABLE public."dg_backend_locations" ADD CONSTRAINT "dg_backend_locations_pkey" PRIMARY KEY (job_id);
ALTER TABLE public."dg_calendar_edit_events" ADD CONSTRAINT "dg_calendar_edit_events_pkey" PRIMARY KEY (command_id);
ALTER TABLE public."dg_calendar_item_events" ADD CONSTRAINT "dg_calendar_item_events_action_type_check" CHECK (action_type = ANY (ARRAY['create'::text, 'schedule'::text, 'unschedule'::text, 'reschedule'::text, 'reorder'::text, 'complete'::text, 'reopen'::text, 'delete'::text, 'split'::text, 'merge'::text, 'included_orders'::text, 'edit'::text, 'convert'::text]));
ALTER TABLE public."dg_calendar_item_events" ADD CONSTRAINT "dg_calendar_item_events_command_id_key" UNIQUE (command_id);
ALTER TABLE public."dg_calendar_item_events" ADD CONSTRAINT "dg_calendar_item_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE public."dg_calendar_item_orders" ADD CONSTRAINT "dg_calendar_item_orders_pkey" PRIMARY KEY (item_id, portion_id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_check" CHECK (item_type <> 'note'::text OR title IS NOT NULL AND btrim(title) <> ''::text);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_customer_name_check" CHECK (customer_name = btrim(customer_name) AND customer_name <> ''::text);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_item_type_check" CHECK (item_type = ANY (ARRAY['delivery'::text, 'customer_pickup'::text, 'note'::text]));
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_pkey" PRIMARY KEY (item_id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_revision_check" CHECK (revision > 0);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_sales_order_check" CHECK (sales_order IS NULL OR sales_order = NULLIF(btrim(sales_order), ''::text));
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_timing_check" CHECK (timing IS NULL OR timing = NULLIF(btrim(timing), ''::text));
ALTER TABLE public."dg_calendar_links" ADD CONSTRAINT "dg_calendar_links_pkey" PRIMARY KEY (link_id);
ALTER TABLE public."dg_capacity_closures" ADD CONSTRAINT "dg_capacity_closures_check" CHECK (end_date >= start_date AND (end_date - start_date) <= 366);
ALTER TABLE public."dg_capacity_closures" ADD CONSTRAINT "dg_capacity_closures_pkey" PRIMARY KEY (closure_id);
ALTER TABLE public."dg_capacity_closures" ADD CONSTRAINT "dg_capacity_closures_title_check" CHECK (title = btrim(title) AND title <> ''::text);
ALTER TABLE public."dg_capacity_exception_events" ADD CONSTRAINT "dg_capacity_exception_events_action_type_check" CHECK (action_type = ANY (ARRAY['create'::text, 'edit'::text, 'delete'::text, 'toggle'::text, 'clear'::text]));
ALTER TABLE public."dg_capacity_exception_events" ADD CONSTRAINT "dg_capacity_exception_events_command_id_key" UNIQUE (command_id);
ALTER TABLE public."dg_capacity_exception_events" ADD CONSTRAINT "dg_capacity_exception_events_entity_type_check" CHECK (entity_type = ANY (ARRAY['closure'::text, 'special_day'::text, 'holiday'::text, 'override'::text]));
ALTER TABLE public."dg_capacity_exception_events" ADD CONSTRAINT "dg_capacity_exception_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE public."dg_capacity_overrides" ADD CONSTRAINT "dg_capacity_overrides_override_capacity_check" CHECK (override_capacity >= 0::numeric AND override_capacity <= 999::numeric);
ALTER TABLE public."dg_capacity_overrides" ADD CONSTRAINT "dg_capacity_overrides_pkey" PRIMARY KEY (company_location, override_date);
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_company_location_check" CHECK (company_location = btrim(company_location) AND company_location <> ''::text);
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_display_name_check" CHECK (display_name = btrim(display_name) AND display_name <> ''::text);
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_pkey" PRIMARY KEY (staff_id);
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_revision_check" CHECK (revision > 0);
ALTER TABLE public."dg_company_calendar_settings" ADD CONSTRAINT "dg_company_calendar_settings_company_location_check" CHECK (company_location = btrim(company_location) AND company_location <> ''::text);
ALTER TABLE public."dg_company_calendar_settings" ADD CONSTRAINT "dg_company_calendar_settings_pkey" PRIMARY KEY (company_location);
ALTER TABLE public."dg_company_calendar_settings" ADD CONSTRAINT "dg_company_calendar_settings_region_code_check" CHECK (region_code = btrim(region_code) AND region_code <> ''::text);
ALTER TABLE public."dg_company_workweek_versions" ADD CONSTRAINT "dg_company_workweek_versions_company_location_check" CHECK (company_location = btrim(company_location) AND company_location <> ''::text);
ALTER TABLE public."dg_company_workweek_versions" ADD CONSTRAINT "dg_company_workweek_versions_company_location_effective_fro_key" UNIQUE (company_location, effective_from);
ALTER TABLE public."dg_company_workweek_versions" ADD CONSTRAINT "dg_company_workweek_versions_pkey" PRIMARY KEY (workweek_version_id);
ALTER TABLE public."dg_company_workweek_versions" ADD CONSTRAINT "dg_company_workweek_versions_revision_check" CHECK (revision > 0);
ALTER TABLE public."dg_company_workweek_weekdays" ADD CONSTRAINT "dg_company_workweek_weekdays_pkey" PRIMARY KEY (workweek_version_id, weekday);
ALTER TABLE public."dg_company_workweek_weekdays" ADD CONSTRAINT "dg_company_workweek_weekdays_weekday_check" CHECK (weekday >= 0 AND weekday <= 6);
ALTER TABLE public."dg_daily_capacity" ADD CONSTRAINT "dg_daily_capacity_available_hours_check" CHECK (available_hours IS NULL OR available_hours >= 0::numeric);
ALTER TABLE public."dg_daily_capacity" ADD CONSTRAINT "dg_daily_capacity_capacity_source_check" CHECK (capacity_source = ANY (ARRAY['override'::text, 'calculated'::text, 'closure'::text, 'unknown'::text]));
ALTER TABLE public."dg_daily_capacity" ADD CONSTRAINT "dg_daily_capacity_check" CHECK (capacity_source = 'unknown'::text AND available_hours IS NULL OR capacity_source <> 'unknown'::text AND available_hours IS NOT NULL);
ALTER TABLE public."dg_daily_capacity" ADD CONSTRAINT "dg_daily_capacity_deduction_hours_check" CHECK (deduction_hours IS NULL OR deduction_hours >= 0::numeric);
ALTER TABLE public."dg_daily_capacity" ADD CONSTRAINT "dg_daily_capacity_pkey" PRIMARY KEY (production_date);
ALTER TABLE public."dg_daily_capacity" ADD CONSTRAINT "dg_daily_capacity_staff_capacity_hours_check" CHECK (staff_capacity_hours IS NULL OR staff_capacity_hours >= 0::numeric);
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_customer_name_check" CHECK (customer_name = btrim(customer_name) AND customer_name <> ''::text);
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_family_key_check" CHECK (family_key ~ '^[0-9]+[05]$'::text);
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_pkey" PRIMARY KEY (portion_id);
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_sales_order_check" CHECK (sales_order ~ '^[0-9]+$'::text);
ALTER TABLE public."dg_job_lines" ADD CONSTRAINT "dg_job_lines_job_line_index_unique" UNIQUE (job_id, line_index);
ALTER TABLE public."dg_job_lines" ADD CONSTRAINT "dg_job_lines_pkey" PRIMARY KEY (line_id);
ALTER TABLE public."dg_jobs" ADD CONSTRAINT "dg_jobs_pkey" PRIMARY KEY (job_id);
ALTER TABLE public."dg_native_job_create_commands" ADD CONSTRAINT "dg_native_job_commands_fingerprint" CHECK (request_fingerprint ~ '^[0-9a-f]{64}$'::text);
ALTER TABLE public."dg_native_job_create_commands" ADD CONSTRAINT "dg_native_job_create_commands_internal_job_id_key" UNIQUE (internal_job_id);
ALTER TABLE public."dg_native_job_create_commands" ADD CONSTRAINT "dg_native_job_create_commands_pkey" PRIMARY KEY (command_id);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_blockers" CHECK (jsonb_typeof(glass_blockers) = 'array'::text);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_calc" CHECK (glass_calc IS NULL OR jsonb_typeof(glass_calc) = 'object'::text);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_glass_status" CHECK (glass_calc_status IS NULL OR (glass_calc_status = ANY (ARRAY['Complete'::text, 'Glass Detail Needed'::text, 'Warning'::text, 'Blocked'::text, 'Manual Override'::text, 'Unsupported'::text, 'Ready'::text, 'Not Needed'::text])));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_index" CHECK (line_index >= 1);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_mode" CHECK (mode = ANY (ARRAY['Interior'::text, 'Exterior'::text]));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_order_unique" UNIQUE (internal_job_id, line_index) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_override" CHECK (glass_override IS NULL OR jsonb_typeof(glass_override) = 'object'::text);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_panel_size_modes" CHECK (NOT jsonb_path_exists(sidelight_specifications, '$[*]?((@."panelSizeMode" != null && @."panelSizeMode" != "standard") && @."panelSizeMode" != "custom")'::jsonpath));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_panels" CHECK (jsonb_typeof(panel_sidelights) = 'array'::text);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_pkey" PRIMARY KEY (line_id);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_qty" CHECK (qty >= 1);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_sidelight_glass_codes" CHECK (NOT jsonb_path_exists(sidelight_specifications, '$[*]?(((@."glassTypeCode" != null && @."glassTypeCode" != "CLEAR") && @."glassTypeCode" != "SATIN_ETCH") && @."glassTypeCode" != "CUSTOM")'::jsonpath));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_sidelight_specifications_shape" CHECK (dg_validate_direct_dimension_glass_source(jsonb_build_object('sidelight_specifications', sidelight_specifications)));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_sidelight_t_bar_sizes" CHECK (NOT jsonb_path_exists(sidelight_specifications, '$[*]?((@."tBarSize" != null && @."tBarSize" != "1.5") && @."tBarSize" != "2.25")'::jsonpath));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_sidelight_type" CHECK (sidelight_type IS NULL OR (sidelight_type = ANY (ARRAY['Glass'::text, 'Panel'::text])));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_status" CHECK (line_status = ANY (ARRAY['Active'::text, 'Archived'::text, 'Merged'::text]));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_transom_glass_type_code" CHECK (transom_glass_type_code IS NULL OR (transom_glass_type_code = ANY (ARRAY['CLEAR'::text, 'SATIN_ETCH'::text, 'CUSTOM'::text])));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_transom_t_bar_size" CHECK (transom_t_bar_size IS NULL OR (transom_t_bar_size = ANY (ARRAY['1.5'::text, '2.25'::text])));
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_units" CHECK (jsonb_typeof(glass_units) = 'array'::text);
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_warnings" CHECK (jsonb_typeof(glass_warnings) = 'array'::text);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_archive" CHECK (archived_at IS NULL AND archived_by_user_id IS NULL OR archived_at IS NOT NULL AND archived_by_user_id IS NOT NULL);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_customer_or_site" CHECK (NULLIF(btrim(customer), ''::text) IS NOT NULL OR NULLIF(btrim(site_address), ''::text) IS NOT NULL);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_dg_format" CHECK (door_go_reference IS NULL OR door_go_reference ~ '^DG-[0-9]{6}$'::text);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_fulfillment_plan" CHECK (fulfillment_plan IS NULL OR (fulfillment_plan = ANY (ARRAY['Delivery'::text, 'Customer Pickup'::text])));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_identifiers_present" CHECK (biztrack_sales_order IS NOT NULL OR door_go_reference IS NOT NULL OR legacy_job_id IS NOT NULL);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_identifiers_trimmed" CHECK ((biztrack_sales_order IS NULL OR biztrack_sales_order = btrim(biztrack_sales_order) AND biztrack_sales_order <> ''::text) AND (door_go_reference IS NULL OR door_go_reference = btrim(door_go_reference) AND door_go_reference <> ''::text) AND (legacy_job_id IS NULL OR legacy_job_id = btrim(legacy_job_id) AND legacy_job_id <> ''::text) AND visible_identifier = btrim(visible_identifier) AND visible_identifier <> ''::text AND (transfer_source_system IS NULL OR transfer_source_system = btrim(transfer_source_system)) AND (transfer_schema IS NULL OR transfer_schema = btrim(transfer_schema)) AND (transfer_source_identifier_value IS NULL OR transfer_source_identifier_value = btrim(transfer_source_identifier_value)));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_legacy_kind" CHECK (legacy_identifier_kind IS NULL OR (legacy_identifier_kind = ANY (ARRAY['biztrack_sales_order'::text, 'door_go_reference'::text, 'legacy_job_id'::text])));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_lifecycle" CHECK (lifecycle_stage = ANY (ARRAY['Draft'::text, 'Confirmed Job'::text]));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_origin" CHECK (origin = ANY (ARRAY['native'::text, 'legacy_transfer'::text]));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_pkey" PRIMARY KEY (internal_job_id);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_po_numbers" CHECK (jsonb_typeof(po_numbers) = 'array'::text);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_provenance" CHECK (origin = 'native'::text AND legacy_job_id IS NULL AND legacy_identifier_kind IS NULL AND door_go_reference IS NOT NULL AND transfer_source_system IS NULL AND transfer_schema IS NULL AND transfer_version IS NULL AND transfer_source_identifier_kind IS NULL AND transfer_source_identifier_value IS NULL AND transfer_source_saved_at IS NULL AND transfer_exported_at IS NULL AND transfer_source_fingerprint IS NULL OR origin = 'legacy_transfer'::text AND legacy_identifier_kind = transfer_source_identifier_kind AND transfer_source_system = 'legacy-doorgo'::text AND transfer_schema = 'doorgo.legacy-job-transfer'::text AND transfer_version = 1 AND (transfer_source_identifier_kind = ANY (ARRAY['biztrack_sales_order'::text, 'door_go_reference'::text, 'legacy_job_id'::text])) AND transfer_source_identifier_value IS NOT NULL AND transfer_source_saved_at IS NOT NULL AND transfer_exported_at IS NOT NULL AND transfer_source_fingerprint IS NOT NULL AND (transfer_source_identifier_kind = 'biztrack_sales_order'::text AND biztrack_sales_order = transfer_source_identifier_value AND door_go_reference IS NULL AND legacy_job_id IS NULL OR transfer_source_identifier_kind = 'door_go_reference'::text AND door_go_reference = transfer_source_identifier_value AND legacy_job_id IS NULL OR transfer_source_identifier_kind = 'legacy_job_id'::text AND legacy_job_id = transfer_source_identifier_value AND door_go_reference IS NULL));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_revision" CHECK (revision >= 1);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_shop_date_source" CHECK (shop_date_source IS NULL OR (shop_date_source = ANY (ARRAY['Automatic'::text, 'Manual'::text, 'Calendar Sync'::text])));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_shop_hours" CHECK (shop_hours IS NULL OR shop_hours >= 0::numeric);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_shop_hours_source" CHECK (shop_hours_source IS NULL OR (shop_hours_source = ANY (ARRAY['Estimated'::text, 'Estimate incomplete'::text, 'Manual'::text, 'Calculated'::text])));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_transfer_fingerprint" CHECK (transfer_source_fingerprint IS NULL OR transfer_source_fingerprint ~ '^[0-9a-f]{64}$'::text);
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_visible_kind" CHECK (visible_identifier_kind = ANY (ARRAY['biztrack_sales_order'::text, 'door_go_reference'::text, 'legacy_job_id'::text]));
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_visible_matches" CHECK (biztrack_sales_order IS NOT NULL AND visible_identifier_kind = 'biztrack_sales_order'::text AND visible_identifier = biztrack_sales_order OR biztrack_sales_order IS NULL AND door_go_reference IS NOT NULL AND visible_identifier_kind = 'door_go_reference'::text AND visible_identifier = door_go_reference OR biztrack_sales_order IS NULL AND door_go_reference IS NULL AND legacy_job_id IS NOT NULL AND visible_identifier_kind = 'legacy_job_id'::text AND visible_identifier = legacy_job_id);
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_check" CHECK (state <> 'pending'::text OR (kind = ANY (ARRAY['admin_reset'::text, 'reactivation'::text])));
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_check1" CHECK ((state = ANY (ARRAY['succeeded'::text, 'failed'::text])) AND outcome IS NOT NULL AND outcome = state OR state = 'superseded'::text AND (outcome IS NULL OR outcome = 'succeeded'::text) OR (state = ANY (ARRAY['pending'::text, 'reserved'::text, 'unknown'::text])) AND outcome IS NULL);
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_check2" CHECK ((state = ANY (ARRAY['succeeded'::text, 'failed'::text, 'superseded'::text])) = (settled_at IS NOT NULL));
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_generation_check" CHECK (generation > 0);
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_kind_check" CHECK (kind = ANY (ARRAY['employee_setup'::text, 'admin_reset'::text, 'reactivation'::text]));
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_outcome_check" CHECK (outcome = ANY (ARRAY['succeeded'::text, 'failed'::text]));
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_pkey" PRIMARY KEY (operation_id);
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_reconciliation_reference_check" CHECK (reconciliation_reference IS NULL OR length(btrim(reconciliation_reference)) >= 1 AND length(btrim(reconciliation_reference)) <= 200);
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_state_check" CHECK (state = ANY (ARRAY['pending'::text, 'reserved'::text, 'unknown'::text, 'succeeded'::text, 'failed'::text, 'superseded'::text]));
ALTER TABLE public."dg_password_setup_state" ADD CONSTRAINT "dg_password_setup_state_check" CHECK (NOT reset_pending OR setup_required);
ALTER TABLE public."dg_password_setup_state" ADD CONSTRAINT "dg_password_setup_state_generation_check" CHECK (generation > 0);
ALTER TABLE public."dg_password_setup_state" ADD CONSTRAINT "dg_password_setup_state_pkey" PRIMARY KEY (user_id);
ALTER TABLE public."dg_permission_assignments" ADD CONSTRAINT "dg_permission_assignments_pkey" PRIMARY KEY (user_id);
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_action_allowed" CHECK (action_type = ANY (ARRAY['completed'::text, 'reopened'::text]));
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_actor_name_valid" CHECK (actor_display_name_snapshot = btrim(actor_display_name_snapshot) AND length(actor_display_name_snapshot) >= 1 AND length(actor_display_name_snapshot) <= 500);
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_command_unique" UNIQUE (command_id);
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_reason_valid" CHECK (reopen_reason IS NULL OR reopen_reason = btrim(reopen_reason) AND length(reopen_reason) >= 1 AND length(reopen_reason) <= 500);
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_transition_valid" CHECK (action_type = 'completed'::text AND previous_completed_at IS NULL AND resulting_completed_at IS NOT NULL AND reopen_reason IS NULL OR action_type = 'reopened'::text AND previous_completed_at IS NOT NULL AND resulting_completed_at IS NULL AND reopen_reason IS NOT NULL);
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete__actor_display_name_snapshot_check" CHECK (actor_display_name_snapshot = btrim(actor_display_name_snapshot) AND length(actor_display_name_snapshot) >= 1 AND length(actor_display_name_snapshot) <= 500);
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete_events_command_id_key" UNIQUE (command_id);
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete_events_detail_check" CHECK (jsonb_typeof(detail) = 'object'::text);
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_action_type_allowed" CHECK (action_type = ANY (ARRAY['recovery_to_today'::text, 'reschedule'::text, 'backdate'::text, 'schedule'::text, 'unschedule'::text]));
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_actor_display_name_not_empty" CHECK (length(btrim(actor_display_name_snapshot)) > 0);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_backdate_reason" CHECK ((action_type = 'backdate'::text) = (reason IS NOT NULL));
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_closed_ack_matches" CHECK (destination_was_closed = closed_date_override_acknowledged);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_command_uidx" UNIQUE (command_id);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_dates_differ" CHECK (from_production_date IS DISTINCT FROM to_production_date);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_hours_valid" CHECK (shop_hours_snapshot IS NULL OR shop_hours_snapshot >= 0::numeric AND shop_hours_snapshot <= 99999999.99 AND shop_hours_snapshot = trunc(shop_hours_snapshot, 2));
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_pkey" PRIMARY KEY (move_id);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_reason_valid" CHECK (reason IS NULL OR reason = btrim(reason) AND length(reason) >= 1 AND length(reason) <= 500);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_recovery_acknowledged" CHECK (action_type <> 'recovery_to_today'::text OR wholly_unstarted_acknowledged = true);
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_source_not_empty" CHECK (length(btrim(source_system)) > 0);
ALTER TABLE public."dg_production_bookings" ADD CONSTRAINT "dg_production_bookings_booking_kind_allowed" CHECK (booking_kind = ANY (ARRAY['production'::text, 'placeholder'::text]));
ALTER TABLE public."dg_production_bookings" ADD CONSTRAINT "dg_production_bookings_pkey" PRIMARY KEY (booking_id);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_actor_type_check" CHECK (actor_type = ANY (ARRAY['office_user'::text, 'shop_tablet'::text, 'system_import'::text]));
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_checkpoint_status_check" CHECK (checkpoint_status = ANY (ARRAY['confirmed'::text, 'superseded'::text, 'voided'::text]));
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_confirmed_not_superseded" CHECK (checkpoint_status <> 'confirmed'::text OR superseded_by_checkpoint_id IS NULL);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_no_self_superseded_by" CHECK (superseded_by_checkpoint_id IS NULL OR superseded_by_checkpoint_id <> checkpoint_id);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_no_self_supersedes" CHECK (supersedes_checkpoint_id IS NULL OR supersedes_checkpoint_id <> checkpoint_id);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_opening_carry_nonnegative" CHECK (opening_carry_hours >= 0::numeric);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_pkey" PRIMARY KEY (checkpoint_id);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_revision_link_required" CHECK (revision_number = 1 AND supersedes_checkpoint_id IS NULL OR revision_number > 1 AND supersedes_checkpoint_id IS NOT NULL);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_revision_positive" CHECK (revision_number > 0);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_series_revision_unique" UNIQUE (checkpoint_series_id, revision_number);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_superseded_has_successor" CHECK (checkpoint_status <> 'superseded'::text OR superseded_by_checkpoint_id IS NOT NULL);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_actor_name_valid" CHECK (actor_display_name_snapshot = btrim(actor_display_name_snapshot) AND length(actor_display_name_snapshot) >= 1 AND length(actor_display_name_snapshot) <= 500);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_authority_allowed" CHECK (authority = ANY (ARRAY['google'::text, 'doorgo'::text]));
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_idempotency_valid" CHECK (idempotency_key IS NULL OR idempotency_key = btrim(idempotency_key) AND length(idempotency_key) >= 1 AND length(idempotency_key) <= 500);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_metadata_object" CHECK (jsonb_typeof(metadata) = 'object'::text);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_pkey" PRIMARY KEY (run_id);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_source_valid" CHECK (source_system = btrim(source_system) AND length(source_system) >= 1 AND length(source_system) <= 100);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_summary_object" CHECK (jsonb_typeof(summary) = 'object'::text);
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_type_allowed" CHECK (run_type = ANY (ARRAY['preview'::text, 'apply'::text, 'cutover'::text]));
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_window_valid" CHECK (window_start <= window_end AND (window_end - window_start) <= 366);
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_actor_type_check" CHECK (actor_type = ANY (ARRAY['office_user'::text, 'shop_tablet'::text, 'system_import'::text]));
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_event_type_check" CHECK (event_type = ANY (ARRAY['completion_confirmed'::text, 'completion_reopened'::text, 'completion_voided'::text]));
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_metadata_object" CHECK (jsonb_typeof(metadata) = 'object'::text);
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_no_self_supersession" CHECK (supersedes_event_id IS NULL OR supersedes_event_id <> event_id);
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE public."dg_regional_holiday_settings" ADD CONSTRAINT "dg_regional_holiday_settings_holiday_year_check" CHECK (holiday_year >= 2000 AND holiday_year <= 2200);
ALTER TABLE public."dg_regional_holiday_settings" ADD CONSTRAINT "dg_regional_holiday_settings_pkey" PRIMARY KEY (company_location, holiday_year, holiday_key);
ALTER TABLE public."dg_settings" ADD CONSTRAINT "dg_settings_pkey" PRIMARY KEY (key);
ALTER TABLE public."dg_special_day_staff" ADD CONSTRAINT "dg_special_day_staff_check" CHECK (productive_hours >= 0::numeric AND productive_hours <= 24::numeric AND productive_hours <= scheduled_hours);
ALTER TABLE public."dg_special_day_staff" ADD CONSTRAINT "dg_special_day_staff_pkey" PRIMARY KEY (special_day_id, staff_id);
ALTER TABLE public."dg_special_day_staff" ADD CONSTRAINT "dg_special_day_staff_scheduled_hours_check" CHECK (scheduled_hours >= 0::numeric AND scheduled_hours <= 24::numeric);
ALTER TABLE public."dg_special_days" ADD CONSTRAINT "dg_special_days_pkey" PRIMARY KEY (special_day_id);
ALTER TABLE public."dg_special_days" ADD CONSTRAINT "dg_special_days_title_check" CHECK (title = btrim(title) AND title <> ''::text);
ALTER TABLE public."dg_staff_away_events" ADD CONSTRAINT "dg_staff_away_events_action_type_check" CHECK (action_type = ANY (ARRAY['create'::text, 'edit'::text, 'delete'::text]));
ALTER TABLE public."dg_staff_away_events" ADD CONSTRAINT "dg_staff_away_events_command_id_key" UNIQUE (command_id);
ALTER TABLE public."dg_staff_away_events" ADD CONSTRAINT "dg_staff_away_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_away_mode_check" CHECK (away_mode = ANY (ARRAY['full_day'::text, 'partial'::text]));
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_check" CHECK (end_date >= start_date AND (end_date - start_date) <= 366);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_check1" CHECK (away_mode = 'full_day'::text AND partial_drag_hours IS NULL OR away_mode = 'partial'::text AND start_date = end_date AND partial_drag_hours IS NOT NULL);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_company_location_check" CHECK (company_location = btrim(company_location) AND company_location <> ''::text);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_partial_drag_hours_check" CHECK (partial_drag_hours >= 0::numeric AND partial_drag_hours <= 24::numeric);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_pkey" PRIMARY KEY (period_id);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_revision_check" CHECK (revision > 0);
ALTER TABLE public."dg_staff_capacity_versions" ADD CONSTRAINT "dg_staff_capacity_versions_capacity_role_check" CHECK (capacity_role = ANY (ARRAY['direct_production'::text, 'support'::text]));
ALTER TABLE public."dg_staff_capacity_versions" ADD CONSTRAINT "dg_staff_capacity_versions_capacity_version_id_capacity_rol_key" UNIQUE (capacity_version_id, capacity_role);
ALTER TABLE public."dg_staff_capacity_versions" ADD CONSTRAINT "dg_staff_capacity_versions_pkey" PRIMARY KEY (capacity_version_id);
ALTER TABLE public."dg_staff_capacity_versions" ADD CONSTRAINT "dg_staff_capacity_versions_staff_id_effective_from_key" UNIQUE (staff_id, effective_from);
ALTER TABLE public."dg_staff_capacity_weekdays" ADD CONSTRAINT "dg_staff_capacity_weekdays_check" CHECK (capacity_role = 'direct_production'::text AND productive_hours >= 0::numeric AND productive_hours <= scheduled_hours AND away_impact_hours IS NULL OR capacity_role = 'support'::text AND productive_hours IS NULL AND away_impact_hours >= 0::numeric AND away_impact_hours <= 24::numeric);
ALTER TABLE public."dg_staff_capacity_weekdays" ADD CONSTRAINT "dg_staff_capacity_weekdays_pkey" PRIMARY KEY (capacity_version_id, weekday);
ALTER TABLE public."dg_staff_capacity_weekdays" ADD CONSTRAINT "dg_staff_capacity_weekdays_scheduled_hours_check" CHECK (scheduled_hours >= 0::numeric AND scheduled_hours <= 24::numeric);
ALTER TABLE public."dg_staff_capacity_weekdays" ADD CONSTRAINT "dg_staff_capacity_weekdays_weekday_check" CHECK (weekday >= 0 AND weekday <= 6);
ALTER TABLE public."dg_user_permissions" ADD CONSTRAINT "dg_user_permissions_access_level_allowed" CHECK (access_level = ANY (ARRAY['none'::text, 'view'::text, 'use'::text]));
ALTER TABLE public."dg_user_permissions" ADD CONSTRAINT "dg_user_permissions_key_not_empty" CHECK (length(btrim(permission_key)) > 0);
ALTER TABLE public."dg_user_permissions" ADD CONSTRAINT "dg_user_permissions_pkey" PRIMARY KEY (user_id, permission_key);
ALTER TABLE public."dg_user_profiles" ADD CONSTRAINT "dg_user_profiles_display_name_not_empty" CHECK (length(btrim(display_name)) > 0);
ALTER TABLE public."dg_user_profiles" ADD CONSTRAINT "dg_user_profiles_pkey" PRIMARY KEY (user_id);
ALTER TABLE public."dg_calendar_edit_events" ADD CONSTRAINT "dg_calendar_edit_events_actor_user_id_fkey" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_calendar_item_events" ADD CONSTRAINT "dg_calendar_item_events_actor_user_id_fkey" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_calendar_item_events" ADD CONSTRAINT "dg_calendar_item_events_item_id_fkey" FOREIGN KEY (item_id) REFERENCES dg_calendar_items(item_id);
ALTER TABLE public."dg_calendar_item_orders" ADD CONSTRAINT "dg_calendar_item_orders_attached_by_user_id_fkey" FOREIGN KEY (attached_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_calendar_item_orders" ADD CONSTRAINT "dg_calendar_item_orders_item_id_fkey" FOREIGN KEY (item_id) REFERENCES dg_calendar_items(item_id);
ALTER TABLE public."dg_calendar_item_orders" ADD CONSTRAINT "dg_calendar_item_orders_portion_id_fkey" FOREIGN KEY (portion_id) REFERENCES dg_fulfillment_order_portions(portion_id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_completed_by_user_id_fkey" FOREIGN KEY (completed_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_current_portion_id_fkey" FOREIGN KEY (current_portion_id) REFERENCES dg_fulfillment_order_portions(portion_id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_deleted_by_user_id_fkey" FOREIGN KEY (deleted_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_linked_internal_job_id_fkey" FOREIGN KEY (linked_internal_job_id) REFERENCES dg_native_jobs(internal_job_id);
ALTER TABLE public."dg_calendar_items" ADD CONSTRAINT "dg_calendar_items_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_closures" ADD CONSTRAINT "dg_capacity_closures_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_closures" ADD CONSTRAINT "dg_capacity_closures_deleted_by_user_id_fkey" FOREIGN KEY (deleted_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_closures" ADD CONSTRAINT "dg_capacity_closures_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_exception_events" ADD CONSTRAINT "dg_capacity_exception_events_actor_user_id_fkey" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_overrides" ADD CONSTRAINT "dg_capacity_overrides_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_overrides" ADD CONSTRAINT "dg_capacity_overrides_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_linked_user_id_fkey" FOREIGN KEY (linked_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public."dg_capacity_staff" ADD CONSTRAINT "dg_capacity_staff_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_company_calendar_settings" ADD CONSTRAINT "dg_company_calendar_settings_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_company_workweek_versions" ADD CONSTRAINT "dg_company_workweek_versions_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_company_workweek_weekdays" ADD CONSTRAINT "dg_company_workweek_weekdays_workweek_version_id_fkey" FOREIGN KEY (workweek_version_id) REFERENCES dg_company_workweek_versions(workweek_version_id) ON DELETE CASCADE;
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_deleted_by_user_id_fkey" FOREIGN KEY (deleted_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_fulfillment_order_portions" ADD CONSTRAINT "dg_fulfillment_order_portions_linked_internal_job_id_fkey" FOREIGN KEY (linked_internal_job_id) REFERENCES dg_native_jobs(internal_job_id);
ALTER TABLE public."dg_job_lines" ADD CONSTRAINT "dg_job_lines_job_id_fkey" FOREIGN KEY (job_id) REFERENCES dg_jobs(job_id) ON DELETE CASCADE;
ALTER TABLE public."dg_native_job_create_commands" ADD CONSTRAINT "dg_native_job_commands_actor_fk" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_job_create_commands" ADD CONSTRAINT "dg_native_job_commands_job_fk" FOREIGN KEY (internal_job_id) REFERENCES dg_native_jobs(internal_job_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_created_by_fk" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_job_fk" FOREIGN KEY (internal_job_id) REFERENCES dg_native_jobs(internal_job_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_job_lines" ADD CONSTRAINT "dg_native_job_lines_updated_by_fk" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_archived_by_fk" FOREIGN KEY (archived_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_created_by_fk" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_native_jobs" ADD CONSTRAINT "dg_native_jobs_updated_by_fk" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_user_id_fkey" FOREIGN KEY (user_id) REFERENCES dg_password_setup_state(user_id);
ALTER TABLE public."dg_password_setup_state" ADD CONSTRAINT "dg_password_setup_state_user_id_fkey" FOREIGN KEY (user_id) REFERENCES dg_user_profiles(user_id);
ALTER TABLE public."dg_permission_assignments" ADD CONSTRAINT "dg_permission_assignments_user_id_fkey" FOREIGN KEY (user_id) REFERENCES dg_user_profiles(user_id) ON DELETE CASCADE;
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_actor_fk" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public."dg_production_booking_completion_events" ADD CONSTRAINT "dg_production_booking_completion_events_booking_fk" FOREIGN KEY (booking_id) REFERENCES dg_production_bookings(booking_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete_events_actor_user_id_fkey" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete_events_booking_id_fkey" FOREIGN KEY (booking_id) REFERENCES dg_production_bookings(booking_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_booking_delete_events" ADD CONSTRAINT "dg_production_booking_delete_events_linked_internal_job_id_fkey" FOREIGN KEY (linked_internal_job_id) REFERENCES dg_native_jobs(internal_job_id) ON DELETE SET NULL;
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_actor_fk" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public."dg_production_booking_moves" ADD CONSTRAINT "dg_production_booking_moves_booking_fk" FOREIGN KEY (booking_id) REFERENCES dg_production_bookings(booking_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_bookings" ADD CONSTRAINT "dg_production_bookings_linked_internal_job_id_fkey" FOREIGN KEY (linked_internal_job_id) REFERENCES dg_native_jobs(internal_job_id);
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_confirmed_by_fk" FOREIGN KEY (confirmed_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_recorded_by_fk" FOREIGN KEY (recorded_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_superseded_by_fk" FOREIGN KEY (superseded_by_checkpoint_id) REFERENCES dg_production_flow_checkpoints(checkpoint_id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE public."dg_production_flow_checkpoints" ADD CONSTRAINT "dg_production_flow_checkpoints_supersedes_fk" FOREIGN KEY (supersedes_checkpoint_id) REFERENCES dg_production_flow_checkpoints(checkpoint_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_reconciliation_runs" ADD CONSTRAINT "dg_production_reconciliation_runs_actor_fk" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_booking_fk" FOREIGN KEY (booking_id) REFERENCES dg_production_bookings(booking_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_recorded_by_fk" FOREIGN KEY (recorded_by_user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE public."dg_production_status_events" ADD CONSTRAINT "dg_production_status_events_supersedes_fk" FOREIGN KEY (supersedes_event_id) REFERENCES dg_production_status_events(event_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_regional_holiday_settings" ADD CONSTRAINT "dg_regional_holiday_settings_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_special_day_staff" ADD CONSTRAINT "dg_special_day_staff_special_day_id_fkey" FOREIGN KEY (special_day_id) REFERENCES dg_special_days(special_day_id) ON DELETE CASCADE;
ALTER TABLE public."dg_special_day_staff" ADD CONSTRAINT "dg_special_day_staff_staff_id_fkey" FOREIGN KEY (staff_id) REFERENCES dg_capacity_staff(staff_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_special_days" ADD CONSTRAINT "dg_special_days_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_special_days" ADD CONSTRAINT "dg_special_days_deleted_by_user_id_fkey" FOREIGN KEY (deleted_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_special_days" ADD CONSTRAINT "dg_special_days_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_staff_away_events" ADD CONSTRAINT "dg_staff_away_events_actor_user_id_fkey" FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_staff_away_events" ADD CONSTRAINT "dg_staff_away_events_period_id_fkey" FOREIGN KEY (period_id) REFERENCES dg_staff_away_periods(period_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_deleted_by_user_id_fkey" FOREIGN KEY (deleted_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_staff_id_fkey" FOREIGN KEY (staff_id) REFERENCES dg_capacity_staff(staff_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_staff_away_periods" ADD CONSTRAINT "dg_staff_away_periods_updated_by_user_id_fkey" FOREIGN KEY (updated_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_staff_capacity_versions" ADD CONSTRAINT "dg_staff_capacity_versions_created_by_user_id_fkey" FOREIGN KEY (created_by_user_id) REFERENCES auth.users(id);
ALTER TABLE public."dg_staff_capacity_versions" ADD CONSTRAINT "dg_staff_capacity_versions_staff_id_fkey" FOREIGN KEY (staff_id) REFERENCES dg_capacity_staff(staff_id) ON DELETE RESTRICT;
ALTER TABLE public."dg_staff_capacity_weekdays" ADD CONSTRAINT "dg_staff_capacity_weekdays_capacity_version_id_capacity_ro_fkey" FOREIGN KEY (capacity_version_id, capacity_role) REFERENCES dg_staff_capacity_versions(capacity_version_id, capacity_role) ON DELETE CASCADE;
ALTER TABLE public."dg_user_permissions" ADD CONSTRAINT "dg_user_permissions_user_fk" FOREIGN KEY (user_id) REFERENCES dg_user_profiles(user_id) ON DELETE CASCADE;
ALTER TABLE public."dg_user_profiles" ADD CONSTRAINT "dg_user_profiles_user_fk" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
CREATE INDEX idx_dg_backend_locations_backend ON public.dg_backend_locations USING btree (backend);
CREATE INDEX idx_dg_backend_locations_updated_at ON public.dg_backend_locations USING btree (updated_at DESC);
CREATE INDEX dg_jobs_updated_at_idx ON public.dg_jobs USING btree (updated_at);
CREATE INDEX dg_jobs_shop_date_idx ON public.dg_jobs USING btree (shop_date);
CREATE INDEX dg_job_lines_job_id_idx ON public.dg_job_lines USING btree (job_id);
CREATE INDEX dg_job_lines_job_id_line_index_idx ON public.dg_job_lines USING btree (job_id, line_index);
CREATE INDEX dg_job_lines_updated_at_idx ON public.dg_job_lines USING btree (updated_at);
CREATE UNIQUE INDEX dg_calendar_links_link_id_uidx ON public.dg_calendar_links USING btree (link_id);
CREATE INDEX dg_calendar_links_job_id_idx ON public.dg_calendar_links USING btree (job_id);
CREATE INDEX dg_calendar_links_calendar_event_id_idx ON public.dg_calendar_links USING btree (calendar_event_id);
CREATE INDEX dg_calendar_links_production_date_idx ON public.dg_calendar_links USING btree (production_date);
CREATE INDEX dg_calendar_links_mirrored_at_idx ON public.dg_calendar_links USING btree (mirrored_at);
CREATE UNIQUE INDEX dg_production_bookings_booking_id_uidx ON public.dg_production_bookings USING btree (booking_id);
CREATE INDEX dg_production_bookings_job_id_idx ON public.dg_production_bookings USING btree (job_id);
CREATE INDEX dg_production_bookings_calendar_event_id_idx ON public.dg_production_bookings USING btree (calendar_event_id);
CREATE INDEX dg_production_bookings_production_date_idx ON public.dg_production_bookings USING btree (production_date);
CREATE INDEX dg_production_bookings_mirrored_at_idx ON public.dg_production_bookings USING btree (mirrored_at);
CREATE INDEX idx_dg_production_bookings_production_date ON public.dg_production_bookings USING btree (production_date);
CREATE INDEX idx_dg_production_bookings_job_id ON public.dg_production_bookings USING btree (job_id);
CREATE INDEX idx_dg_production_bookings_status ON public.dg_production_bookings USING btree (status);
CREATE INDEX idx_dg_production_bookings_salesperson ON public.dg_production_bookings USING btree (salesperson);
CREATE INDEX idx_dg_production_bookings_production_date_status ON public.dg_production_bookings USING btree (production_date, status);
CREATE UNIQUE INDEX dg_production_status_events_source_idempotency_uidx ON public.dg_production_status_events USING btree (source_system, idempotency_key) WHERE (idempotency_key IS NOT NULL);
CREATE INDEX dg_production_status_events_booking_effective_idx ON public.dg_production_status_events USING btree (booking_id, effective_at DESC, recorded_at DESC);
CREATE INDEX dg_production_status_events_booking_recorded_idx ON public.dg_production_status_events USING btree (booking_id, recorded_at DESC);
CREATE INDEX dg_production_status_events_type_effective_idx ON public.dg_production_status_events USING btree (event_type, effective_at DESC);
CREATE UNIQUE INDEX dg_production_flow_checkpoints_confirmed_date_uidx ON public.dg_production_flow_checkpoints USING btree (production_date) WHERE (checkpoint_status = 'confirmed'::text);
CREATE INDEX dg_production_flow_checkpoints_latest_confirmed_idx ON public.dg_production_flow_checkpoints USING btree (production_date DESC) WHERE (checkpoint_status = 'confirmed'::text);
CREATE INDEX dg_production_flow_checkpoints_series_revision_idx ON public.dg_production_flow_checkpoints USING btree (checkpoint_series_id, revision_number DESC);
CREATE INDEX dg_production_flow_checkpoints_recorded_idx ON public.dg_production_flow_checkpoints USING btree (recorded_at DESC);
CREATE INDEX dg_production_booking_moves_booking_moved_idx ON public.dg_production_booking_moves USING btree (booking_id, moved_at DESC);
CREATE INDEX dg_production_booking_moves_from_date_idx ON public.dg_production_booking_moves USING btree (from_production_date DESC, moved_at DESC);
CREATE INDEX dg_production_booking_completion_events_booking_occurred_idx ON public.dg_production_booking_completion_events USING btree (booking_id, occurred_at DESC);
CREATE INDEX dg_production_booking_completion_events_production_date_idx ON public.dg_production_booking_completion_events USING btree (production_date DESC, occurred_at DESC);
CREATE UNIQUE INDEX dg_native_jobs_sales_order_unique ON public.dg_native_jobs USING btree (lower(btrim(biztrack_sales_order))) WHERE (biztrack_sales_order IS NOT NULL);
CREATE UNIQUE INDEX dg_native_jobs_dg_reference_unique ON public.dg_native_jobs USING btree (lower(btrim(door_go_reference))) WHERE (door_go_reference IS NOT NULL);
CREATE UNIQUE INDEX dg_native_jobs_legacy_id_unique ON public.dg_native_jobs USING btree (lower(btrim(legacy_job_id))) WHERE (legacy_job_id IS NOT NULL);
CREATE UNIQUE INDEX dg_native_jobs_visible_identifier_unique ON public.dg_native_jobs USING btree (lower(btrim(visible_identifier)));
CREATE INDEX dg_native_jobs_archive_updated_idx ON public.dg_native_jobs USING btree (archived_at, updated_at DESC);
CREATE INDEX dg_native_jobs_updated_idx ON public.dg_native_jobs USING btree (updated_at DESC);
CREATE INDEX dg_native_jobs_created_by_idx ON public.dg_native_jobs USING btree (created_by_user_id);
CREATE INDEX dg_native_job_lines_job_status_order_idx ON public.dg_native_job_lines USING btree (internal_job_id, line_status, line_index);
CREATE INDEX dg_native_job_lines_updated_idx ON public.dg_native_job_lines USING btree (updated_at);
CREATE UNIQUE INDEX dg_native_jobs_transfer_fingerprint_unique ON public.dg_native_jobs USING btree (transfer_source_fingerprint) WHERE (transfer_source_fingerprint IS NOT NULL);
CREATE UNIQUE INDEX dg_native_jobs_transfer_source_unique ON public.dg_native_jobs USING btree (lower(transfer_source_system), transfer_source_identifier_kind, lower(transfer_source_identifier_value)) WHERE (transfer_source_identifier_value IS NOT NULL);
CREATE UNIQUE INDEX dg_production_bookings_calendar_event_identity_uidx ON public.dg_production_bookings USING btree (calendar_id, calendar_event_id) WHERE ((calendar_id IS NOT NULL) AND (btrim(calendar_id) <> ''::text) AND (calendar_event_id IS NOT NULL) AND (btrim(calendar_event_id) <> ''::text));
CREATE UNIQUE INDEX dg_calendar_links_calendar_event_identity_uidx ON public.dg_calendar_links USING btree (calendar_id, calendar_event_id) WHERE ((calendar_id IS NOT NULL) AND (btrim(calendar_id) <> ''::text) AND (calendar_event_id IS NOT NULL) AND (btrim(calendar_event_id) <> ''::text));
CREATE INDEX dg_production_reconciliation_runs_occurred_idx ON public.dg_production_reconciliation_runs USING btree (occurred_at DESC);
CREATE INDEX dg_production_reconciliation_runs_window_idx ON public.dg_production_reconciliation_runs USING btree (window_start, window_end, occurred_at DESC);
CREATE UNIQUE INDEX dg_production_reconciliation_runs_source_idempotency_uidx ON public.dg_production_reconciliation_runs USING btree (source_system, idempotency_key) WHERE (idempotency_key IS NOT NULL);
CREATE INDEX dg_production_bookings_day_order_idx ON public.dg_production_bookings USING btree (production_date, day_order, booking_id);
CREATE INDEX dg_calendar_items_schedule_order_idx ON public.dg_calendar_items USING btree (scheduled_date, day_order, item_id) WHERE (deleted_at IS NULL);
CREATE INDEX dg_calendar_items_job_idx ON public.dg_calendar_items USING btree (linked_internal_job_id) WHERE (deleted_at IS NULL);
CREATE INDEX dg_calendar_item_events_item_idx ON public.dg_calendar_item_events USING btree (item_id, occurred_at DESC);
CREATE INDEX dg_production_bookings_linked_job_idx ON public.dg_production_bookings USING btree (linked_internal_job_id) WHERE (linked_internal_job_id IS NOT NULL);
CREATE UNIQUE INDEX dg_production_one_current_linked_job_idx ON public.dg_production_bookings USING btree (linked_internal_job_id) WHERE ((linked_internal_job_id IS NOT NULL) AND (booking_kind = 'production'::text) AND (deleted_at IS NULL) AND (cancelled_at IS NULL) AND (completed_at IS NULL) AND (status = 'active'::text) AND (schedule_status = 'confirmed'::text) AND (board_visible IS DISTINCT FROM false));
CREATE INDEX dg_calendar_item_orders_portion_idx ON public.dg_calendar_item_orders USING btree (portion_id, item_id);
CREATE INDEX dg_fulfillment_order_portions_family_idx ON public.dg_fulfillment_order_portions USING btree (linked_internal_job_id, family_key, sales_order);
CREATE UNIQUE INDEX dg_fulfillment_order_portions_current_order_idx ON public.dg_fulfillment_order_portions USING btree (linked_internal_job_id, sales_order) WHERE (deleted_at IS NULL);
CREATE UNIQUE INDEX dg_calendar_items_one_current_portion_idx ON public.dg_calendar_items USING btree (current_portion_id) WHERE ((current_portion_id IS NOT NULL) AND (deleted_at IS NULL) AND (completed_at IS NULL));
CREATE INDEX dg_production_booking_delete_events_booking_idx ON public.dg_production_booking_delete_events USING btree (booking_id, occurred_at DESC);
CREATE UNIQUE INDEX dg_capacity_staff_location_name_active_idx ON public.dg_capacity_staff USING btree (company_location, lower(display_name)) WHERE active;
CREATE INDEX dg_staff_capacity_versions_resolution_idx ON public.dg_staff_capacity_versions USING btree (staff_id, effective_from DESC);
CREATE INDEX dg_company_workweek_resolution_idx ON public.dg_company_workweek_versions USING btree (company_location, effective_from DESC);
CREATE INDEX dg_staff_away_periods_range_idx ON public.dg_staff_away_periods USING btree (company_location, start_date, end_date) WHERE (deleted_at IS NULL);
CREATE INDEX dg_staff_away_periods_staff_idx ON public.dg_staff_away_periods USING btree (staff_id, start_date DESC);
CREATE INDEX dg_staff_away_events_period_idx ON public.dg_staff_away_events USING btree (period_id, occurred_at DESC);
CREATE INDEX dg_capacity_closures_range_idx ON public.dg_capacity_closures USING btree (company_location, start_date, end_date) WHERE (deleted_at IS NULL);
CREATE UNIQUE INDEX dg_special_days_date_active_idx ON public.dg_special_days USING btree (company_location, special_date) WHERE (deleted_at IS NULL);
CREATE INDEX dg_capacity_exception_events_entity_idx ON public.dg_capacity_exception_events USING btree (company_location, entity_type, entity_key, occurred_at DESC);
CREATE UNIQUE INDEX dg_password_one_unresolved_write ON public.dg_password_operations USING btree (user_id) WHERE (state = ANY (ARRAY['reserved'::text, 'unknown'::text]));
CREATE UNIQUE INDEX dg_password_one_pending_reset ON public.dg_password_operations USING btree (user_id) WHERE (state = 'pending'::text);
CREATE POLICY "dg_business_setup_complete" ON public."dg_calendar_item_events" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_calendar_item_events_view" ON public."dg_calendar_item_events" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((EXISTS ( SELECT 1
   FROM dg_user_profiles p
  WHERE ((p.user_id = auth.uid()) AND (p.active = true)))) AND (EXISTS ( SELECT 1
   FROM dg_user_permissions p
  WHERE ((p.user_id = auth.uid()) AND (p.permission_key = 'calendar'::text) AND (p.access_level = ANY (ARRAY['view'::text, 'use'::text])))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_calendar_item_orders" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_calendar_item_orders_view" ON public."dg_calendar_item_orders" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((EXISTS ( SELECT 1
   FROM dg_user_profiles p
  WHERE ((p.user_id = auth.uid()) AND (p.active = true)))) AND (EXISTS ( SELECT 1
   FROM dg_user_permissions p
  WHERE ((p.user_id = auth.uid()) AND (p.permission_key = ANY (ARRAY['calendar'::text, 'jobs'::text])) AND (p.access_level = ANY (ARRAY['view'::text, 'use'::text])))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_calendar_items" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_calendar_items_view" ON public."dg_calendar_items" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((EXISTS ( SELECT 1
   FROM dg_user_profiles p
  WHERE ((p.user_id = auth.uid()) AND (p.active = true)))) AND (EXISTS ( SELECT 1
   FROM dg_user_permissions p
  WHERE ((p.user_id = auth.uid()) AND (p.permission_key = 'calendar'::text) AND (p.access_level = ANY (ARRAY['view'::text, 'use'::text])))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_capacity_closures" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_capacity_closures_read" ON public."dg_capacity_closures" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_capacity_exception_events" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_capacity_exception_events_read" ON public."dg_capacity_exception_events" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_capacity_overrides" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_capacity_overrides_read" ON public."dg_capacity_overrides" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_capacity_staff" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_capacity_staff_settings_read" ON public."dg_capacity_staff" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_company_calendar_settings" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_company_calendar_settings_read" ON public."dg_company_calendar_settings" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_company_workweek_versions" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_company_workweek_versions_settings_read" ON public."dg_company_workweek_versions" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_company_workweek_weekdays" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_company_workweek_weekdays_settings_read" ON public."dg_company_workweek_weekdays" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM dg_company_workweek_versions v
  WHERE ((v.workweek_version_id = dg_company_workweek_weekdays.workweek_version_id) AND (v.company_location = dg_settings_scope(false))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_fulfillment_order_portions" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_fulfillment_order_portions_view" ON public."dg_fulfillment_order_portions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((EXISTS ( SELECT 1
   FROM dg_user_profiles p
  WHERE ((p.user_id = auth.uid()) AND (p.active = true)))) AND (EXISTS ( SELECT 1
   FROM dg_user_permissions p
  WHERE ((p.user_id = auth.uid()) AND (p.permission_key = ANY (ARRAY['calendar'::text, 'jobs'::text])) AND (p.access_level = ANY (ARRAY['view'::text, 'use'::text])))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_production_booking_delete_events" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_production_booking_delete_events_view" ON public."dg_production_booking_delete_events" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((EXISTS ( SELECT 1
   FROM dg_user_profiles p
  WHERE ((p.user_id = auth.uid()) AND (p.active = true)))) AND (EXISTS ( SELECT 1
   FROM dg_user_permissions p
  WHERE ((p.user_id = auth.uid()) AND (p.permission_key = 'production'::text) AND (p.access_level = ANY (ARRAY['view'::text, 'use'::text])))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_regional_holiday_settings" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_regional_holiday_settings_read" ON public."dg_regional_holiday_settings" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_special_day_staff" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_special_day_staff_read" ON public."dg_special_day_staff" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM dg_special_days d
  WHERE ((d.special_day_id = dg_special_day_staff.special_day_id) AND (d.company_location = dg_settings_scope(false))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_special_days" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_special_days_read" ON public."dg_special_days" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_settings_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_staff_away_events" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_staff_away_events_view" ON public."dg_staff_away_events" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM dg_staff_away_periods p
  WHERE ((p.period_id = dg_staff_away_events.period_id) AND (p.company_location = dg_staff_away_scope(false))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_staff_away_periods" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_staff_away_periods_view" ON public."dg_staff_away_periods" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((company_location = dg_staff_away_scope(false)));
CREATE POLICY "dg_business_setup_complete" ON public."dg_staff_capacity_versions" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_staff_capacity_versions_settings_read" ON public."dg_staff_capacity_versions" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM dg_capacity_staff s
  WHERE ((s.staff_id = dg_staff_capacity_versions.staff_id) AND (s.company_location = dg_settings_scope(false))))));
CREATE POLICY "dg_business_setup_complete" ON public."dg_staff_capacity_weekdays" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (dg_business_eligible());
CREATE POLICY "dg_staff_capacity_weekdays_settings_read" ON public."dg_staff_capacity_weekdays" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM (dg_staff_capacity_versions v
     JOIN dg_capacity_staff s ON ((s.staff_id = v.staff_id)))
  WHERE ((v.capacity_version_id = dg_staff_capacity_weekdays.capacity_version_id) AND (s.company_location = dg_settings_scope(false))))));
CREATE POLICY "dg_user_permissions_read_own" ON public."dg_user_permissions" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((( SELECT auth.uid() AS uid) = user_id));
CREATE POLICY "dg_user_profiles_read_own" ON public."dg_user_profiles" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((( SELECT auth.uid() AS uid) = user_id));
CREATE TRIGGER dg_calendar_item_orders_assign_current AFTER INSERT OR UPDATE OF portion_id ON dg_calendar_item_orders FOR EACH ROW EXECUTE FUNCTION assign_current_fulfillment_portion();
CREATE CONSTRAINT TRIGGER dg_calendar_item_orders_one_active_owner AFTER INSERT OR UPDATE OF item_id, portion_id ON dg_calendar_item_orders DEFERRABLE INITIALLY IMMEDIATE FOR EACH ROW EXECUTE FUNCTION enforce_active_fulfillment_order_ownership();
CREATE TRIGGER dg_calendar_items_enforce_current_portion BEFORE INSERT OR UPDATE OF current_portion_id, item_type, linked_internal_job_id, order_family_key, sales_order, deleted_at, completed_at ON dg_calendar_items FOR EACH ROW EXECUTE FUNCTION enforce_current_fulfillment_portion();
CREATE TRIGGER dg_calendar_items_ensure_primary_order AFTER INSERT OR UPDATE OF linked_internal_job_id, item_type, deleted_at ON dg_calendar_items FOR EACH ROW EXECUTE FUNCTION ensure_primary_fulfillment_order_membership();
CREATE TRIGGER dg_calendar_items_prevent_duplicate_linked_fulfillment BEFORE INSERT OR UPDATE OF linked_internal_job_id, item_type, deleted_at, completed_at ON dg_calendar_items FOR EACH ROW EXECUTE FUNCTION prevent_duplicate_linked_fulfillment_item();
CREATE TRIGGER dg_calendar_items_sync_fulfillment_to_job AFTER INSERT OR UPDATE OF item_type, scheduled_date, completed_at, deleted_at ON dg_calendar_items FOR EACH ROW EXECUTE FUNCTION sync_calendar_fulfillment_to_native_job();
CREATE TRIGGER dg_daily_capacity_apply_staff_away BEFORE INSERT OR UPDATE ON dg_daily_capacity FOR EACH ROW EXECUTE FUNCTION dg_apply_staff_away_to_capacity_row();
CREATE TRIGGER dg_fulfillment_portions_retire_current_item AFTER UPDATE OF deleted_at ON dg_fulfillment_order_portions FOR EACH ROW EXECUTE FUNCTION retire_deleted_fulfillment_portion_item();
CREATE TRIGGER dg_guard_administrator_profile BEFORE DELETE OR UPDATE OF active ON dg_user_profiles FOR EACH ROW EXECUTE FUNCTION dg_guard_administrator_profile();
CREATE TRIGGER dg_native_jobs_identity_immutability BEFORE UPDATE ON dg_native_jobs FOR EACH ROW EXECUTE FUNCTION dg_enforce_native_job_identity_immutability();
CREATE TRIGGER dg_native_jobs_sync_calendar_obligations AFTER INSERT OR UPDATE OF shop_date, shop_hours, customer, biztrack_sales_order, salesperson, visible_identifier ON dg_native_jobs FOR EACH ROW EXECUTE FUNCTION sync_native_job_calendar_obligations();
CREATE TRIGGER dg_native_jobs_sync_fulfillment_obligation AFTER INSERT OR UPDATE OF fulfillment_plan, delivery_date, customer_pickup_date ON dg_native_jobs FOR EACH ROW EXECUTE FUNCTION sync_native_job_fulfillment_obligation();
CREATE TRIGGER dg_production_booking_completion_events_immutable BEFORE DELETE OR UPDATE ON dg_production_booking_completion_events FOR EACH ROW EXECUTE FUNCTION reject_production_booking_completion_event_mutation();
CREATE TRIGGER dg_production_booking_delete_events_immutable BEFORE DELETE OR UPDATE ON dg_production_booking_delete_events FOR EACH ROW EXECUTE FUNCTION reject_production_booking_delete_event_mutation();
CREATE TRIGGER dg_production_booking_moves_immutable BEFORE DELETE OR UPDATE ON dg_production_booking_moves FOR EACH ROW EXECUTE FUNCTION reject_production_booking_move_mutation();
CREATE TRIGGER dg_production_bookings_assign_day_order BEFORE INSERT OR UPDATE OF production_date, day_order ON dg_production_bookings FOR EACH ROW EXECUTE FUNCTION assign_production_booking_day_order();
CREATE TRIGGER dg_production_bookings_assign_native_link BEFORE INSERT OR UPDATE OF job_id ON dg_production_bookings FOR EACH ROW EXECUTE FUNCTION assign_native_production_job_link();
CREATE CONSTRAINT TRIGGER dg_production_flow_checkpoints_link_consistency AFTER INSERT OR UPDATE OF checkpoint_series_id, production_date, supersedes_checkpoint_id, superseded_by_checkpoint_id ON dg_production_flow_checkpoints DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION validate_production_flow_checkpoint_links();
CREATE TRIGGER dg_production_reconciliation_runs_immutable BEFORE DELETE OR UPDATE ON dg_production_reconciliation_runs FOR EACH ROW EXECUTE FUNCTION reject_production_reconciliation_run_mutation();
CREATE TRIGGER dg_production_status_events_immutable BEFORE DELETE OR UPDATE ON dg_production_status_events FOR EACH ROW EXECUTE FUNCTION reject_production_status_event_mutation();
CREATE CONSTRAINT TRIGGER dg_production_status_events_same_booking_supersession AFTER INSERT OR UPDATE OF booking_id, supersedes_event_id ON dg_production_status_events DEFERRABLE INITIALLY IMMEDIATE FOR EACH ROW EXECUTE FUNCTION validate_production_status_event_supersession();
REVOKE ALL ON TABLE public."dg_administration_guard" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_backend_locations" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_calendar_edit_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_calendar_item_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_calendar_item_orders" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_calendar_items" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_calendar_links" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_capacity_closures" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_capacity_exception_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_capacity_overrides" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_capacity_staff" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_company_calendar_settings" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_company_workweek_versions" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_company_workweek_weekdays" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_daily_capacity" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_fulfillment_order_portions" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_job_lines" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_jobs" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_native_job_create_commands" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_native_job_lines" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_native_jobs" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_password_operations" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_password_setup_state" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_permission_assignments" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_booking_completion_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_booking_delete_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_booking_moves" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_bookings" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_flow_checkpoints" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_reconciliation_runs" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_production_status_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_regional_holiday_settings" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_settings" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_special_day_staff" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_special_days" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_staff_away_events" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_staff_away_periods" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_staff_capacity_versions" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_staff_capacity_weekdays" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_user_permissions" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public."dg_user_profiles" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public."dg_native_job_reference_seq" FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."add_fulfillment_backorder"(p_command_id uuid, p_linked_internal_job_id uuid, p_sales_order text, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."add_fulfillment_backorder_auto"(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."apply_google_production_reconciliation_existing"(p_changes jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."apply_google_production_reconciliation_new"(p_events jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."assign_current_fulfillment_portion"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."assign_native_production_job_link"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."assign_production_booking_day_order"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_complete_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_item_edit_snapshot"(p_key text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_linked_fulfillment_notes"(p_internal_job_ids uuid[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_place_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_reopen_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_reorder_production_day"(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_reorder_production_needs_attention"(p_expected_booking_ids text[], p_ordered_booking_ids text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_reschedule_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."calendar_staff_away_capacity_drag_max"(p_staff_id uuid, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."complete_fulfillment_orders"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_fulfilled_sales_orders text[], p_remaining_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."complete_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."convert_calendar_note"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination text, p_scheduled_date date, p_linked_internal_job_id uuid, p_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_staff_id uuid, p_end_date date, p_away_mode text, p_partial_drag_hours numeric, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."create_calendar_item"(p_command_id uuid, p_item_type text, p_scheduled_date date, p_linked_internal_job_id uuid, p_customer_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_fulfillment_note text, p_title text, p_details text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."create_production_flow_checkpoint"(p_checkpoint_id uuid, p_production_date date, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric, p_calculation_version text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."delete_calendar_item"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."delete_calendar_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_updated_at timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."delete_capacity_closure"(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."delete_fulfillment_backorder"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_order text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."delete_special_day"(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."delete_staff_away_period"(p_command_id uuid, p_period_id uuid, p_expected_revision bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_admin_list_users"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_admin_provision_user"(p_user_id uuid, p_display_name text, p_company_location text, p_active boolean, p_permissions jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_admin_require_password_change"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_admin_set_user_active"(p_user_id uuid, p_active boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_admin_update_permissions"(p_user_id uuid, p_permissions jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_apply_staff_away_to_capacity_row"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_archive_native_job"(p_internal_job_id uuid, p_expected_revision bigint, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_business_eligible"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_calendar_exception_scope"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_calendar_require_use"(p_require_production boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_capacity_exception_is_closed"(p_location text, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_capacity_override_value"(p_location text, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_create_native_job"(p_command_id uuid, p_origin text, p_legacy_job_id text, p_legacy_identifier_kind text, p_header jsonb, p_lines jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_create_transferred_native_job"(p_command_id uuid, p_provenance jsonb, p_header jsonb, p_lines jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_delete_native_job"(p_internal_job_id uuid, p_expected_revision bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_effective_module_grants"(p_grants jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_enforce_native_job_identity_immutability"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_fulfillment_day_order"(p_date date, p_exclude uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_get_native_job"(p_internal_job_id uuid, p_include_archived boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_gregorian_easter"(p_year integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_guard_administrator_profile"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_guard_last_administrator"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_job_production_is_complete"(p_job_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_list_native_jobs"(p_include_archived boolean, p_limit integer, p_cursor_updated_at timestamp with time zone, p_cursor_internal_job_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_deactivate"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_employee_snapshot"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_finish"(p_user_id uuid, p_operation_id uuid, p_outcome text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_lock_state"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_reconcile"(p_user_id uuid, p_operation_id uuid, p_outcome text, p_evidence_reference text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_request_reactivation"(p_user_id uuid, p_operation_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_request_reset"(p_user_id uuid, p_operation_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_require_change"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_reserve"(p_user_id uuid, p_operation_id uuid, p_generation bigint, p_kind text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_password_settle"(p_user_id uuid, p_operation_id uuid, p_outcome text, p_reconciliation text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_recalculate_capacity_exception_date"(p_location text, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_recalculate_capacity_exception_range"(p_location text, p_start date, p_end date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_recalculate_staff_away_capacity"(p_location text, p_start date, p_end date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_refresh_effective_module_grants"(p_user_id uuid, p_grants jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_regional_holiday_candidates"(p_region text, p_year integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_require_business_access"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_sales_order_family"(p_sales_order text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_settings_scope"(p_require_use boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_special_day_capacity"(p_location text, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_staff_away_deduction"(p_location text, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_staff_away_full_day_impact"(p_staff_id uuid, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_staff_away_is_working_day"(p_location text, p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_staff_away_legacy_roster_key"(p_location text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_staff_away_scope"(p_require_use boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_staff_away_write_location"(p_staff_id uuid, p_period_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_update_native_door_labels"(p_internal_job_id uuid, p_line_id uuid, p_changes jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_update_native_job"(p_internal_job_id uuid, p_expected_revision bigint, p_header jsonb, p_lines jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_users_record"(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_users_require_access"(p_write boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_users_validate_permissions"(p_permissions jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."dg_validate_direct_dimension_glass_source"(p_line jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."enforce_active_fulfillment_order_ownership"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."enforce_current_fulfillment_portion"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."ensure_primary_fulfillment_order_membership"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."load_calendar_staff_away_range"(p_start date, p_end_exclusive date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."load_capacity_exceptions_calendar_range"(p_start date, p_end_exclusive date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."load_effective_daily_capacity"(p_start date, p_end_exclusive date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."load_manager_capacity_configuration"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."load_manager_capacity_exceptions"(p_year integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."load_staff_away_calendar_range"(p_start date, p_end_exclusive date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."move_calendar_item"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination_date date, p_closed_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."move_fulfillment_order"(p_command_id uuid, p_source_item_id uuid, p_sales_order text, p_destination_date date, p_destination_item_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."move_production_booking_to_today"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_wholly_unstarted_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."parse_production_booking_date"(p_value text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."place_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."prevent_duplicate_linked_fulfillment_item"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."preview_google_production_reconciliation"(p_events jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."preview_missing_google_production_bookings"(p_events jsonb, p_start_date date, p_end_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."preview_new_google_production_events"(p_events jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."read_production_flow_checkpoint_day"(p_production_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."read_recent_production_flow_checkpoint_history"(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."read_recent_production_recovery_bookings"(p_start_date date, p_end_date date, p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."record_production_reconciliation_run"(p_run_type text, p_window_start date, p_window_end date, p_summary jsonb, p_metadata jsonb, p_idempotency_key text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reject_production_booking_completion_event_mutation"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reject_production_booking_delete_event_mutation"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reject_production_booking_move_mutation"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reject_production_reconciliation_run_mutation"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reject_production_status_event_mutation"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reopen_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reorder_calendar_items"(p_scheduled_date date, p_expected_keys text[], p_ordered_keys text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reorder_production_day"(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reorder_production_needs_attention"(p_expected_booking_ids text[], p_ordered_booking_ids text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."reschedule_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."resolve_manager_capacity_configuration"(p_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."retire_deleted_fulfillment_portion_item"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."revise_production_flow_checkpoint"(p_new_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric, p_calculation_version text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_calendar_item_edit"(p_command_id uuid, p_expected jsonb, p_values jsonb, p_closed_acknowledged boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_capacity_closure"(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint, p_start_date date, p_end_date date, p_title text, p_details text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_capacity_override"(p_command_id uuid, p_date date, p_override_capacity numeric, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_capacity_staff_configuration"(p_command_id uuid, p_staff_id uuid, p_expected_staff_revision bigint, p_display_name text, p_active boolean, p_effective_from date, p_capacity_role text, p_weekdays jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_company_workweek"(p_command_id uuid, p_effective_from date, p_weekdays smallint[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_special_day"(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint, p_date date, p_title text, p_details text, p_staff jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."save_staff_away_period"(p_command_id uuid, p_period_id uuid, p_expected_revision bigint, p_staff_id uuid, p_start_date date, p_end_date date, p_mode text, p_partial_drag_hours numeric, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."schedule_linked_fulfillment"(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."search_calendar_linkable_jobs"(p_query text, p_item_type text, p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."set_calendar_item_completion"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_completed boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."set_fulfillment_included_orders"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_orders text[], p_confirm_reassignment boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."set_fulfillment_item_type"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_item_type text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."set_fulfillment_order_dispositions"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_send_sales_orders text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."set_regional_holiday_enabled"(p_command_id uuid, p_year integer, p_holiday_key text, p_enabled boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."sync_calendar_fulfillment_to_native_job"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."sync_native_job_calendar_obligations"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."sync_native_job_fulfillment_obligation"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."sync_native_job_shop_date_to_production"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."update_calendar_note"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_title text, p_details text, p_linked_internal_job_id uuid, p_salesperson text, p_scheduled_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."validate_production_flow_checkpoint_links"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."validate_production_status_event_supersession"() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public."void_production_flow_checkpoint"(p_void_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_note text) FROM PUBLIC, anon, authenticated, service_role;
GRANT REFERENCES ON TABLE public."dg_production_flow_checkpoints" TO "anon";
GRANT TRIGGER ON TABLE public."dg_production_flow_checkpoints" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_production_flow_checkpoints" TO "anon";
GRANT REFERENCES ON TABLE public."dg_production_flow_checkpoints" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_production_flow_checkpoints" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_production_flow_checkpoints" TO "authenticated";
GRANT INSERT ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_flow_checkpoints" TO "service_role";
GRANT INSERT ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_reconciliation_runs" TO "service_role";
GRANT INSERT ON TABLE public."dg_backend_locations" TO "anon";
GRANT SELECT ON TABLE public."dg_backend_locations" TO "anon";
GRANT UPDATE ON TABLE public."dg_backend_locations" TO "anon";
GRANT DELETE ON TABLE public."dg_backend_locations" TO "anon";
GRANT TRUNCATE ON TABLE public."dg_backend_locations" TO "anon";
GRANT REFERENCES ON TABLE public."dg_backend_locations" TO "anon";
GRANT TRIGGER ON TABLE public."dg_backend_locations" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_backend_locations" TO "anon";
GRANT INSERT ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT SELECT ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT UPDATE ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT DELETE ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT TRUNCATE ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_backend_locations" TO "authenticated";
GRANT INSERT ON TABLE public."dg_backend_locations" TO "service_role";
GRANT SELECT ON TABLE public."dg_backend_locations" TO "service_role";
GRANT UPDATE ON TABLE public."dg_backend_locations" TO "service_role";
GRANT DELETE ON TABLE public."dg_backend_locations" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_backend_locations" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_backend_locations" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_backend_locations" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_backend_locations" TO "service_role";
GRANT INSERT ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_calendar_edit_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_item_events" TO "anon";
GRANT REFERENCES ON TABLE public."dg_calendar_item_events" TO "anon";
GRANT TRIGGER ON TABLE public."dg_calendar_item_events" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_calendar_item_events" TO "anon";
GRANT SELECT ON TABLE public."dg_calendar_item_events" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_calendar_item_events" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_calendar_item_events" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_calendar_item_events" TO "authenticated";
GRANT INSERT ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_calendar_item_events" TO "service_role";
GRANT INSERT ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT UPDATE ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT DELETE ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_calendar_item_orders" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_item_orders" TO "authenticated";
GRANT SELECT ON TABLE public."dg_calendar_items" TO "anon";
GRANT REFERENCES ON TABLE public."dg_calendar_items" TO "anon";
GRANT TRIGGER ON TABLE public."dg_calendar_items" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_calendar_items" TO "anon";
GRANT SELECT ON TABLE public."dg_calendar_items" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_calendar_items" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_calendar_items" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_calendar_items" TO "authenticated";
GRANT INSERT ON TABLE public."dg_calendar_items" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_items" TO "service_role";
GRANT UPDATE ON TABLE public."dg_calendar_items" TO "service_role";
GRANT DELETE ON TABLE public."dg_calendar_items" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_calendar_items" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_calendar_items" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_calendar_items" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_calendar_items" TO "service_role";
GRANT INSERT ON TABLE public."dg_calendar_links" TO "anon";
GRANT SELECT ON TABLE public."dg_calendar_links" TO "anon";
GRANT UPDATE ON TABLE public."dg_calendar_links" TO "anon";
GRANT DELETE ON TABLE public."dg_calendar_links" TO "anon";
GRANT REFERENCES ON TABLE public."dg_calendar_links" TO "anon";
GRANT TRIGGER ON TABLE public."dg_calendar_links" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_calendar_links" TO "anon";
GRANT INSERT ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT SELECT ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT UPDATE ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT DELETE ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_calendar_links" TO "authenticated";
GRANT INSERT ON TABLE public."dg_calendar_links" TO "service_role";
GRANT SELECT ON TABLE public."dg_calendar_links" TO "service_role";
GRANT UPDATE ON TABLE public."dg_calendar_links" TO "service_role";
GRANT DELETE ON TABLE public."dg_calendar_links" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_calendar_links" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_calendar_links" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_calendar_links" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_calendar_links" TO "service_role";
GRANT INSERT ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT UPDATE ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT DELETE ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_capacity_closures" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_closures" TO "authenticated";
GRANT INSERT ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT SELECT ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT UPDATE ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT DELETE ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_company_calendar_settings" TO "service_role";
GRANT SELECT ON TABLE public."dg_company_calendar_settings" TO "authenticated";
GRANT INSERT ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT SELECT ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT UPDATE ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT DELETE ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_company_workweek_versions" TO "service_role";
GRANT SELECT ON TABLE public."dg_company_workweek_versions" TO "authenticated";
GRANT INSERT ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT SELECT ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT UPDATE ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT DELETE ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_company_workweek_weekdays" TO "service_role";
GRANT SELECT ON TABLE public."dg_company_workweek_weekdays" TO "authenticated";
GRANT INSERT ON TABLE public."dg_daily_capacity" TO "anon";
GRANT SELECT ON TABLE public."dg_daily_capacity" TO "anon";
GRANT UPDATE ON TABLE public."dg_daily_capacity" TO "anon";
GRANT DELETE ON TABLE public."dg_daily_capacity" TO "anon";
GRANT REFERENCES ON TABLE public."dg_daily_capacity" TO "anon";
GRANT TRIGGER ON TABLE public."dg_daily_capacity" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_daily_capacity" TO "anon";
GRANT INSERT ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT SELECT ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT UPDATE ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT DELETE ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_daily_capacity" TO "authenticated";
GRANT INSERT ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT SELECT ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT UPDATE ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT DELETE ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_daily_capacity" TO "service_role";
GRANT INSERT ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_capacity_exception_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_exception_events" TO "authenticated";
GRANT INSERT ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT UPDATE ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT DELETE ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_capacity_overrides" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_overrides" TO "authenticated";
GRANT INSERT ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT UPDATE ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT DELETE ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_capacity_staff" TO "service_role";
GRANT SELECT ON TABLE public."dg_capacity_staff" TO "authenticated";
GRANT INSERT ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT SELECT ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT UPDATE ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT DELETE ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_fulfillment_order_portions" TO "service_role";
GRANT SELECT ON TABLE public."dg_fulfillment_order_portions" TO "authenticated";
GRANT INSERT ON TABLE public."dg_job_lines" TO "anon";
GRANT SELECT ON TABLE public."dg_job_lines" TO "anon";
GRANT UPDATE ON TABLE public."dg_job_lines" TO "anon";
GRANT DELETE ON TABLE public."dg_job_lines" TO "anon";
GRANT TRUNCATE ON TABLE public."dg_job_lines" TO "anon";
GRANT REFERENCES ON TABLE public."dg_job_lines" TO "anon";
GRANT TRIGGER ON TABLE public."dg_job_lines" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_job_lines" TO "anon";
GRANT INSERT ON TABLE public."dg_job_lines" TO "authenticated";
GRANT SELECT ON TABLE public."dg_job_lines" TO "authenticated";
GRANT UPDATE ON TABLE public."dg_job_lines" TO "authenticated";
GRANT DELETE ON TABLE public."dg_job_lines" TO "authenticated";
GRANT TRUNCATE ON TABLE public."dg_job_lines" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_job_lines" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_job_lines" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_job_lines" TO "authenticated";
GRANT INSERT ON TABLE public."dg_job_lines" TO "service_role";
GRANT SELECT ON TABLE public."dg_job_lines" TO "service_role";
GRANT UPDATE ON TABLE public."dg_job_lines" TO "service_role";
GRANT DELETE ON TABLE public."dg_job_lines" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_job_lines" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_job_lines" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_job_lines" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_job_lines" TO "service_role";
GRANT INSERT ON TABLE public."dg_jobs" TO "anon";
GRANT SELECT ON TABLE public."dg_jobs" TO "anon";
GRANT UPDATE ON TABLE public."dg_jobs" TO "anon";
GRANT DELETE ON TABLE public."dg_jobs" TO "anon";
GRANT REFERENCES ON TABLE public."dg_jobs" TO "anon";
GRANT TRIGGER ON TABLE public."dg_jobs" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_jobs" TO "anon";
GRANT INSERT ON TABLE public."dg_jobs" TO "authenticated";
GRANT SELECT ON TABLE public."dg_jobs" TO "authenticated";
GRANT UPDATE ON TABLE public."dg_jobs" TO "authenticated";
GRANT DELETE ON TABLE public."dg_jobs" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_jobs" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_jobs" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_jobs" TO "authenticated";
GRANT INSERT ON TABLE public."dg_jobs" TO "service_role";
GRANT SELECT ON TABLE public."dg_jobs" TO "service_role";
GRANT UPDATE ON TABLE public."dg_jobs" TO "service_role";
GRANT DELETE ON TABLE public."dg_jobs" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_jobs" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_jobs" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_jobs" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_jobs" TO "service_role";
GRANT INSERT ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_booking_completion_events" TO "service_role";
GRANT INSERT ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_booking_delete_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_booking_delete_events" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_production_booking_moves" TO "anon";
GRANT TRIGGER ON TABLE public."dg_production_booking_moves" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_production_booking_moves" TO "anon";
GRANT REFERENCES ON TABLE public."dg_production_booking_moves" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_production_booking_moves" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_production_booking_moves" TO "authenticated";
GRANT INSERT ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_booking_moves" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_bookings" TO "anon";
GRANT REFERENCES ON TABLE public."dg_production_bookings" TO "anon";
GRANT TRIGGER ON TABLE public."dg_production_bookings" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_production_bookings" TO "anon";
GRANT SELECT ON TABLE public."dg_production_bookings" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_production_bookings" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_production_bookings" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_production_bookings" TO "authenticated";
GRANT INSERT ON TABLE public."dg_production_bookings" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_bookings" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_bookings" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_bookings" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_bookings" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_bookings" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_bookings" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_bookings" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_status_events" TO "anon";
GRANT REFERENCES ON TABLE public."dg_production_status_events" TO "anon";
GRANT TRIGGER ON TABLE public."dg_production_status_events" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_production_status_events" TO "anon";
GRANT SELECT ON TABLE public."dg_production_status_events" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_production_status_events" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_production_status_events" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_production_status_events" TO "authenticated";
GRANT INSERT ON TABLE public."dg_production_status_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_production_status_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_production_status_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_production_status_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_production_status_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_production_status_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_production_status_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_production_status_events" TO "service_role";
GRANT INSERT ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT SELECT ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT UPDATE ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT DELETE ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_regional_holiday_settings" TO "service_role";
GRANT SELECT ON TABLE public."dg_regional_holiday_settings" TO "authenticated";
GRANT INSERT ON TABLE public."dg_settings" TO "anon";
GRANT SELECT ON TABLE public."dg_settings" TO "anon";
GRANT UPDATE ON TABLE public."dg_settings" TO "anon";
GRANT DELETE ON TABLE public."dg_settings" TO "anon";
GRANT TRUNCATE ON TABLE public."dg_settings" TO "anon";
GRANT REFERENCES ON TABLE public."dg_settings" TO "anon";
GRANT TRIGGER ON TABLE public."dg_settings" TO "anon";
GRANT MAINTAIN ON TABLE public."dg_settings" TO "anon";
GRANT INSERT ON TABLE public."dg_settings" TO "authenticated";
GRANT SELECT ON TABLE public."dg_settings" TO "authenticated";
GRANT UPDATE ON TABLE public."dg_settings" TO "authenticated";
GRANT DELETE ON TABLE public."dg_settings" TO "authenticated";
GRANT TRUNCATE ON TABLE public."dg_settings" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_settings" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_settings" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_settings" TO "authenticated";
GRANT INSERT ON TABLE public."dg_settings" TO "service_role";
GRANT SELECT ON TABLE public."dg_settings" TO "service_role";
GRANT UPDATE ON TABLE public."dg_settings" TO "service_role";
GRANT DELETE ON TABLE public."dg_settings" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_settings" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_settings" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_settings" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_settings" TO "service_role";
GRANT INSERT ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT SELECT ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT UPDATE ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT DELETE ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_special_day_staff" TO "service_role";
GRANT SELECT ON TABLE public."dg_special_day_staff" TO "authenticated";
GRANT INSERT ON TABLE public."dg_special_days" TO "service_role";
GRANT SELECT ON TABLE public."dg_special_days" TO "service_role";
GRANT UPDATE ON TABLE public."dg_special_days" TO "service_role";
GRANT DELETE ON TABLE public."dg_special_days" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_special_days" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_special_days" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_special_days" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_special_days" TO "service_role";
GRANT SELECT ON TABLE public."dg_special_days" TO "authenticated";
GRANT INSERT ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT UPDATE ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT DELETE ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_staff_away_events" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_away_events" TO "authenticated";
GRANT INSERT ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT UPDATE ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT DELETE ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_staff_away_periods" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_away_periods" TO "authenticated";
GRANT INSERT ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT UPDATE ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT DELETE ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_staff_capacity_versions" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_capacity_versions" TO "authenticated";
GRANT INSERT ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT UPDATE ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT DELETE ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_staff_capacity_weekdays" TO "service_role";
GRANT SELECT ON TABLE public."dg_staff_capacity_weekdays" TO "authenticated";
GRANT SELECT ON TABLE public."dg_user_permissions" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_user_permissions" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_user_permissions" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_user_permissions" TO "authenticated";
GRANT INSERT ON TABLE public."dg_user_permissions" TO "service_role";
GRANT SELECT ON TABLE public."dg_user_permissions" TO "service_role";
GRANT UPDATE ON TABLE public."dg_user_permissions" TO "service_role";
GRANT DELETE ON TABLE public."dg_user_permissions" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_user_permissions" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_user_permissions" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_user_permissions" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_user_permissions" TO "service_role";
GRANT SELECT ON TABLE public."dg_user_profiles" TO "authenticated";
GRANT REFERENCES ON TABLE public."dg_user_profiles" TO "authenticated";
GRANT TRIGGER ON TABLE public."dg_user_profiles" TO "authenticated";
GRANT MAINTAIN ON TABLE public."dg_user_profiles" TO "authenticated";
GRANT INSERT ON TABLE public."dg_user_profiles" TO "service_role";
GRANT SELECT ON TABLE public."dg_user_profiles" TO "service_role";
GRANT UPDATE ON TABLE public."dg_user_profiles" TO "service_role";
GRANT DELETE ON TABLE public."dg_user_profiles" TO "service_role";
GRANT TRUNCATE ON TABLE public."dg_user_profiles" TO "service_role";
GRANT REFERENCES ON TABLE public."dg_user_profiles" TO "service_role";
GRANT TRIGGER ON TABLE public."dg_user_profiles" TO "service_role";
GRANT MAINTAIN ON TABLE public."dg_user_profiles" TO "service_role";
GRANT EXECUTE ON FUNCTION public."assign_production_booking_day_order"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_complete_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_complete_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_place_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_place_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_reopen_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_reopen_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."reopen_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reopen_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_completed_at timestamp with time zone, p_reason text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."delete_staff_away_period"(p_command_id uuid, p_period_id uuid, p_expected_revision bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_admin_update_permissions"(p_user_id uuid, p_permissions jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_calendar_exception_scope"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_delete_native_job"(p_internal_job_id uuid, p_expected_revision bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."revise_production_flow_checkpoint"(p_new_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric, p_calculation_version text, p_note text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."revise_production_flow_checkpoint"(p_new_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric, p_calculation_version text, p_note text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_get_native_job"(p_internal_job_id uuid, p_include_archived boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_password_request_reactivation"(p_user_id uuid, p_operation_id uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_recalculate_capacity_exception_date"(p_location text, p_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_recalculate_capacity_exception_range"(p_location text, p_start date, p_end date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_regional_holiday_candidates"(p_region text, p_year integer) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_staff_away_scope"(p_require_use boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_update_native_job"(p_internal_job_id uuid, p_expected_revision bigint, p_header jsonb, p_lines jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."ensure_primary_fulfillment_order_membership"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."reject_production_status_event_mutation"() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public."reject_production_status_event_mutation"() TO "anon";
GRANT EXECUTE ON FUNCTION public."reject_production_status_event_mutation"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reject_production_status_event_mutation"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."preview_new_google_production_events"(p_events jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."preview_new_google_production_events"(p_events jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_reschedule_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_reschedule_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_calendar_item_edit"(p_command_id uuid, p_expected jsonb, p_values jsonb, p_closed_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."save_calendar_item_edit"(p_command_id uuid, p_expected jsonb, p_values jsonb, p_closed_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."set_regional_holiday_enabled"(p_command_id uuid, p_year integer, p_holiday_key text, p_enabled boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."set_regional_holiday_enabled"(p_command_id uuid, p_year integer, p_holiday_key text, p_enabled boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."sync_native_job_calendar_obligations"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."sync_native_job_fulfillment_obligation"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."validate_production_flow_checkpoint_links"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_business_eligible"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_business_eligible"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_calendar_require_use"(p_require_production boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_capacity_exception_is_closed"(p_location text, p_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."apply_google_production_reconciliation_existing"(p_changes jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."apply_google_production_reconciliation_existing"(p_changes jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION public."apply_google_production_reconciliation_new"(p_events jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."apply_google_production_reconciliation_new"(p_events jsonb, p_window_start date, p_window_end date, p_idempotency_key text, p_metadata jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_capacity_override_value"(p_location text, p_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_create_native_job"(p_command_id uuid, p_origin text, p_legacy_job_id text, p_legacy_identifier_kind text, p_header jsonb, p_lines jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_create_transferred_native_job"(p_command_id uuid, p_provenance jsonb, p_header jsonb, p_lines jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."add_fulfillment_backorder"(p_command_id uuid, p_linked_internal_job_id uuid, p_sales_order text, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."add_fulfillment_backorder"(p_command_id uuid, p_linked_internal_job_id uuid, p_sales_order text, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."add_fulfillment_backorder_auto"(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."add_fulfillment_backorder_auto"(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."assign_current_fulfillment_portion"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."assign_native_production_job_link"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_item_edit_snapshot"(p_key text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_item_edit_snapshot"(p_key text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_reorder_production_day"(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_reorder_production_day"(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_reorder_production_needs_attention"(p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_reorder_production_needs_attention"(p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_staff_away_capacity_drag_max"(p_staff_id uuid, p_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."complete_fulfillment_orders"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_fulfilled_sales_orders text[], p_remaining_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."complete_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."complete_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_fulfillment_day_order"(p_date date, p_exclude uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."convert_calendar_note"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination text, p_scheduled_date date, p_linked_internal_job_id uuid, p_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_staff_id uuid, p_end_date date, p_away_mode text, p_partial_drag_hours numeric, p_reason text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."convert_calendar_note"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination text, p_scheduled_date date, p_linked_internal_job_id uuid, p_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_staff_id uuid, p_end_date date, p_away_mode text, p_partial_drag_hours numeric, p_reason text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."create_calendar_item"(p_command_id uuid, p_item_type text, p_scheduled_date date, p_linked_internal_job_id uuid, p_customer_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_fulfillment_note text, p_title text, p_details text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."create_calendar_item"(p_command_id uuid, p_item_type text, p_scheduled_date date, p_linked_internal_job_id uuid, p_customer_name text, p_sales_order text, p_salesperson text, p_shop_hours numeric, p_timing text, p_fulfillment_note text, p_title text, p_details text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."create_production_flow_checkpoint"(p_checkpoint_id uuid, p_production_date date, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric, p_calculation_version text, p_note text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."create_production_flow_checkpoint"(p_checkpoint_id uuid, p_production_date date, p_opening_carry_hours numeric, p_calculated_opening_carry_snapshot numeric, p_calculation_version text, p_note text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_gregorian_easter"(p_year integer) TO "service_role";
GRANT EXECUTE ON FUNCTION public."delete_calendar_item"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."delete_calendar_item"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint) TO "service_role";
GRANT EXECUTE ON FUNCTION public."delete_calendar_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_updated_at timestamp with time zone) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."delete_calendar_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_expected_updated_at timestamp with time zone) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_sales_order_family"(p_sales_order text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."delete_capacity_closure"(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."delete_capacity_closure"(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint) TO "service_role";
GRANT EXECUTE ON FUNCTION public."delete_fulfillment_backorder"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_order text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."delete_fulfillment_backorder"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_order text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."delete_special_day"(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."delete_special_day"(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_admin_list_users"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_admin_provision_user"(p_user_id uuid, p_display_name text, p_company_location text, p_active boolean, p_permissions jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_archive_native_job"(p_internal_job_id uuid, p_expected_revision bigint, p_reason text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_password_deactivate"(p_user_id uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_password_employee_snapshot"(p_user_id uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_password_finish"(p_user_id uuid, p_operation_id uuid, p_outcome text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_password_reconcile"(p_user_id uuid, p_operation_id uuid, p_outcome text, p_evidence_reference text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_password_request_reset"(p_user_id uuid, p_operation_id uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_password_require_change"(p_user_id uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_password_reserve"(p_user_id uuid, p_operation_id uuid, p_generation bigint, p_kind text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_require_business_access"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_require_business_access"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_settings_scope"(p_require_use boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."dg_settings_scope"(p_require_use boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_special_day_capacity"(p_location text, p_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."place_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."place_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."enforce_active_fulfillment_order_ownership"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."enforce_current_fulfillment_portion"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."load_capacity_exceptions_calendar_range"(p_start date, p_end_exclusive date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."load_capacity_exceptions_calendar_range"(p_start date, p_end_exclusive date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."load_manager_capacity_configuration"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."load_manager_capacity_configuration"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."load_manager_capacity_exceptions"(p_year integer) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."load_manager_capacity_exceptions"(p_year integer) TO "service_role";
GRANT EXECUTE ON FUNCTION public."load_staff_away_calendar_range"(p_start date, p_end_exclusive date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."load_staff_away_calendar_range"(p_start date, p_end_exclusive date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."move_calendar_item"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination_date date, p_closed_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."move_calendar_item"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_destination_date date, p_closed_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."move_fulfillment_order"(p_command_id uuid, p_source_item_id uuid, p_sales_order text, p_destination_date date, p_destination_item_id uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION public."move_production_booking_to_today"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_wholly_unstarted_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."move_production_booking_to_today"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_wholly_unstarted_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."parse_production_booking_date"(p_value text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."prevent_duplicate_linked_fulfillment_item"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."preview_google_production_reconciliation"(p_events jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."preview_google_production_reconciliation"(p_events jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION public."preview_missing_google_production_bookings"(p_events jsonb, p_start_date date, p_end_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."preview_missing_google_production_bookings"(p_events jsonb, p_start_date date, p_end_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."read_production_flow_checkpoint_day"(p_production_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."read_production_flow_checkpoint_day"(p_production_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."read_recent_production_flow_checkpoint_history"(p_limit integer) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."read_recent_production_flow_checkpoint_history"(p_limit integer) TO "service_role";
GRANT EXECUTE ON FUNCTION public."read_recent_production_recovery_bookings"(p_start_date date, p_end_date date, p_limit integer) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."read_recent_production_recovery_bookings"(p_start_date date, p_end_date date, p_limit integer) TO "service_role";
GRANT EXECUTE ON FUNCTION public."record_production_reconciliation_run"(p_run_type text, p_window_start date, p_window_end date, p_summary jsonb, p_metadata jsonb, p_idempotency_key text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."record_production_reconciliation_run"(p_run_type text, p_window_start date, p_window_end date, p_summary jsonb, p_metadata jsonb, p_idempotency_key text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."reject_production_booking_completion_event_mutation"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."reject_production_booking_delete_event_mutation"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."reject_production_booking_move_mutation"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."reject_production_reconciliation_run_mutation"() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public."reject_production_reconciliation_run_mutation"() TO "anon";
GRANT EXECUTE ON FUNCTION public."reject_production_reconciliation_run_mutation"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reject_production_reconciliation_run_mutation"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."reorder_calendar_items"(p_scheduled_date date, p_expected_keys text[], p_ordered_keys text[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reorder_calendar_items"(p_scheduled_date date, p_expected_keys text[], p_ordered_keys text[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."reorder_production_day"(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reorder_production_day"(p_production_date date, p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."reorder_production_needs_attention"(p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reorder_production_needs_attention"(p_expected_booking_ids text[], p_ordered_booking_ids text[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."reschedule_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."reschedule_production_booking"(p_command_id uuid, p_booking_id text, p_expected_production_date date, p_destination_production_date date, p_wholly_unstarted_acknowledged boolean, p_backdate_reason text, p_closed_date_override_acknowledged boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."resolve_manager_capacity_configuration"(p_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."resolve_manager_capacity_configuration"(p_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."retire_deleted_fulfillment_portion_item"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_capacity_closure"(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint, p_start_date date, p_end_date date, p_title text, p_details text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."save_capacity_closure"(p_command_id uuid, p_closure_id uuid, p_expected_revision bigint, p_start_date date, p_end_date date, p_title text, p_details text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_capacity_override"(p_command_id uuid, p_date date, p_override_capacity numeric, p_reason text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."save_capacity_override"(p_command_id uuid, p_date date, p_override_capacity numeric, p_reason text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_capacity_staff_configuration"(p_command_id uuid, p_staff_id uuid, p_expected_staff_revision bigint, p_display_name text, p_active boolean, p_effective_from date, p_capacity_role text, p_weekdays jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."save_capacity_staff_configuration"(p_command_id uuid, p_staff_id uuid, p_expected_staff_revision bigint, p_display_name text, p_active boolean, p_effective_from date, p_capacity_role text, p_weekdays jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_company_workweek"(p_command_id uuid, p_effective_from date, p_weekdays smallint[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."save_company_workweek"(p_command_id uuid, p_effective_from date, p_weekdays smallint[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_special_day"(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint, p_date date, p_title text, p_details text, p_staff jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."save_special_day"(p_command_id uuid, p_special_day_id uuid, p_expected_revision bigint, p_date date, p_title text, p_details text, p_staff jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION public."save_staff_away_period"(p_command_id uuid, p_period_id uuid, p_expected_revision bigint, p_staff_id uuid, p_start_date date, p_end_date date, p_mode text, p_partial_drag_hours numeric, p_reason text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."schedule_linked_fulfillment"(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."schedule_linked_fulfillment"(p_command_id uuid, p_linked_internal_job_id uuid, p_item_type text, p_scheduled_date date, p_timing text, p_fulfillment_note text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."search_calendar_linkable_jobs"(p_query text, p_item_type text, p_limit integer) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."search_calendar_linkable_jobs"(p_query text, p_item_type text, p_limit integer) TO "service_role";
GRANT EXECUTE ON FUNCTION public."set_calendar_item_completion"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_completed boolean) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."set_calendar_item_completion"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_completed boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."set_fulfillment_included_orders"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_sales_orders text[], p_confirm_reassignment boolean) TO "service_role";
GRANT EXECUTE ON FUNCTION public."set_fulfillment_item_type"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_item_type text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."set_fulfillment_item_type"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_item_type text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."set_fulfillment_order_dispositions"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_send_sales_orders text[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."sync_calendar_fulfillment_to_native_job"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."sync_native_job_shop_date_to_production"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."update_calendar_note"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_title text, p_details text, p_linked_internal_job_id uuid, p_salesperson text, p_scheduled_date date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."update_calendar_note"(p_command_id uuid, p_item_id uuid, p_expected_revision bigint, p_title text, p_details text, p_linked_internal_job_id uuid, p_salesperson text, p_scheduled_date date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."validate_production_status_event_supersession"() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public."validate_production_status_event_supersession"() TO "anon";
GRANT EXECUTE ON FUNCTION public."validate_production_status_event_supersession"() TO "authenticated";
GRANT EXECUTE ON FUNCTION public."validate_production_status_event_supersession"() TO "service_role";
GRANT EXECUTE ON FUNCTION public."void_production_flow_checkpoint"(p_void_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_note text) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."void_production_flow_checkpoint"(p_void_checkpoint_id uuid, p_production_date date, p_expected_checkpoint_id uuid, p_expected_revision_number integer, p_note text) TO "service_role";
GRANT EXECUTE ON FUNCTION public."calendar_linked_fulfillment_notes"(p_internal_job_ids uuid[]) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."calendar_linked_fulfillment_notes"(p_internal_job_ids uuid[]) TO "service_role";
GRANT EXECUTE ON FUNCTION public."load_effective_daily_capacity"(p_start date, p_end_exclusive date) TO "service_role";
GRANT EXECUTE ON FUNCTION public."load_calendar_staff_away_range"(p_start date, p_end_exclusive date) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_update_native_door_labels"(p_internal_job_id uuid, p_line_id uuid, p_changes jsonb) TO "authenticated";
GRANT EXECUTE ON FUNCTION public."dg_list_native_jobs"(p_include_archived boolean, p_limit integer, p_cursor_updated_at timestamp with time zone, p_cursor_internal_job_id uuid) TO "authenticated";
ALTER TABLE public."dg_user_profiles" ADD CONSTRAINT "dg_user_profiles_test_accounts" CHECK (user_id IN ('d0600000-0000-4000-8000-000000000001','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000003','d0600000-0000-4000-8000-000000000004'));
ALTER TABLE public."dg_user_permissions" ADD CONSTRAINT "dg_user_permissions_test_accounts" CHECK (user_id IN ('d0600000-0000-4000-8000-000000000001','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000003','d0600000-0000-4000-8000-000000000004'));
ALTER TABLE public."dg_permission_assignments" ADD CONSTRAINT "dg_permission_assignments_test_accounts" CHECK (user_id IN ('d0600000-0000-4000-8000-000000000001','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000003','d0600000-0000-4000-8000-000000000004'));
ALTER TABLE public."dg_password_setup_state" ADD CONSTRAINT "dg_password_setup_state_test_accounts" CHECK (user_id IN ('d0600000-0000-4000-8000-000000000001','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000003','d0600000-0000-4000-8000-000000000004'));
ALTER TABLE public."dg_password_operations" ADD CONSTRAINT "dg_password_operations_test_accounts" CHECK (user_id IN ('d0600000-0000-4000-8000-000000000001','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000003','d0600000-0000-4000-8000-000000000004'));
COMMIT;
