-- =============================================================
-- JUDICIAL GPT - CONSOLIDATED DATABASE SCRIPTS
-- =============================================================
-- This file aggregates all project SQL scripts in one place.
-- Original individual .sql files are preserved and can still be
-- run independently. This file is for convenience only.
--
-- IMPORTANT:
-- - Review section comments before running everything at once.
-- - Some scripts are alternative approaches (e.g. SAFE vs COMPLETE
--   migrations, FIX vs FINAL scripts). Only run the ones that
--   match your current setup.
-- =============================================================

-- -------------------------------------------------------------
-- SECTION 1: CORE SCHEMA / MIGRATIONS
-- -------------------------------------------------------------

-- File: create_user_profiles_table.sql
\i 'create_user_profiles_table.sql'

-- File: complete_database_migration.sql
\i 'complete_database_migration.sql'

-- File: safe_database_migration.sql
\i 'safe_database_migration.sql'

-- File: final_database_setup.sql
\i 'final_database_setup.sql'

-- -------------------------------------------------------------
-- SECTION 2: EMAIL VERIFICATION & AUTH-RELATED QUERIES
-- -------------------------------------------------------------

-- File: email_verification_migration.sql
\i 'email_verification_migration.sql'

-- File: disable_email_confirmation.sql
\i 'disable_email_confirmation.sql'

-- File: disable_supabase_email_confirmation.sql
\i 'disable_supabase_email_confirmation.sql'

-- File: sync_auth_users_to_profiles.sql
\i 'sync_auth_users_to_profiles.sql'

-- File: fix_user_signup_trigger.sql
\i 'fix_user_signup_trigger.sql'

-- File: fix_user_signup_trigger_updated.sql
\i 'fix_user_signup_trigger_updated.sql'

-- -------------------------------------------------------------
-- SECTION 3: ADMIN & SYSTEM SETTINGS
-- -------------------------------------------------------------

-- File: admin_system_settings_migration.sql
\i 'admin_system_settings_migration.sql'

-- File: admin_system_settings_migration_FIXED.sql
\i 'admin_system_settings_migration_FIXED.sql'

-- File: FINAL_ADMIN_FIX_ALL_IN_ONE.sql
\i 'FINAL_ADMIN_FIX_ALL_IN_ONE.sql'

-- File: add_user_status_roles.sql
\i 'add_user_status_roles.sql'

-- File: make_existing_user_admin.sql
\i 'make_existing_user_admin.sql'

-- File: create_admin_manual.sql
\i 'create_admin_manual.sql'

-- -------------------------------------------------------------
-- SECTION 4: PERMISSIONS / RLS / ADMIN VISIBILITY FIXES
-- -------------------------------------------------------------

-- File: fix_admin_anon_access.sql
\i 'fix_admin_anon_access.sql'

-- File: fix_admin_rls_policies.sql
\i 'fix_admin_rls_policies.sql'

-- File: fix_conversation_permissions.sql
\i 'fix_conversation_permissions.sql'

-- File: fix_infinite_recursion.sql
\i 'fix_infinite_recursion.sql'

-- -------------------------------------------------------------
-- SECTION 5: DATA SEEDING & SAMPLE DATA
-- -------------------------------------------------------------

-- File: add_sample_conversations.sql
\i 'add_sample_conversations.sql'

-- -------------------------------------------------------------
-- SECTION 6: DIAGNOSTICS / DEBUGGING / CHECK QUERIES
-- -------------------------------------------------------------

-- File: check_schema.sql
\i 'check_schema.sql'

-- File: check_schema_location.sql
\i 'check_schema_location.sql'

-- File: debug_and_fix.sql
\i 'debug_and_fix.sql'

-- File: diagnose_admin_issue.sql
\i 'diagnose_admin_issue.sql'

-- =============================================================
-- END OF CONSOLIDATED SCRIPT
-- =============================================================
