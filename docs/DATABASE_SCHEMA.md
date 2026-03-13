# NyayaSetu — Database Schema

## Enums

```sql
-- Role and status enums
CREATE TYPE app_role AS ENUM (
  'public', 'user', 'advocate', 'advocate_junior',
  'admin', 'super_admin', 'verification', 'support'
);

CREATE TYPE verification_status AS ENUM (
  'pending', 'in_review', 'approved', 'rejected', 'suspended'
);

CREATE TYPE kyc_status AS ENUM ('none', 'pending', 'verified', 'rejected');

CREATE TYPE order_type AS ENUM ('consultation', 'case_hire');
CREATE TYPE order_status AS ENUM (
  'draft', 'pending_payment', 'paid', 'in_progress', 'completed', 'cancelled', 'refunded', 'disputed'
);

CREATE TYPE payment_intent_status AS ENUM (
  'created', 'pending', 'succeeded', 'failed', 'cancelled', 'refunded'
);

CREATE TYPE milestone_status AS ENUM (
  'pending', 'in_progress', 'submitted', 'approved', 'released', 'disputed', 'cancelled'
);

CREATE TYPE payout_request_status AS ENUM (
  'pending', 'approved', 'processing', 'completed', 'failed', 'cancelled'
);

CREATE TYPE case_status AS ENUM (
  'lead', 'intake', 'proposal_sent', 'hired', 'in_progress', 'completed', 'cancelled', 'disputed'
);

CREATE TYPE conversation_type AS ENUM ('direct', 'case');
CREATE TYPE document_category AS ENUM (
  'kyc', 'case', 'notice', 'fir', 'affidavit', 'vakalatnama', 'billing', 'other'
);

CREATE TYPE dispute_status AS ENUM ('open', 'under_review', 'resolved', 'closed');
CREATE TYPE dispute_type AS ENUM ('payment', 'service', 'refund', 'other');
```

## Core Tables

### Identity & Profiles
- **profiles** (id=uuid FK auth.users, role, display_name, full_name, email, phone, avatar_url, locale, kyc_status, created_at, updated_at, deleted_at)
- **advocate_profiles** (id, user_id FK profiles, bar_council_state_id, enrollment_number, years_of_practice, consultation_fee_min, consultation_fee_max, bio, is_online_available, verification_status, rejection_reason, verified_at, created_at, updated_at, deleted_at)
- **addresses** (id, profile_id, type: billing|office|residential, state_id, district_id, city_id, line1, line2, pincode, created_at, updated_at)
- **identity_documents** (id, profile_id, type: aadhaar|pan|passport, document_url, status, verified_at, created_at, updated_at)

### Location (India)
- **states** (id, name, code, created_at)
- **districts** (id, state_id, name, created_at)
- **cities** (id, district_id, name, created_at)
- **police_stations** (id, district_id, city_id, name, created_at)
- **courts** (id, state_id, district_id, name, type, created_at)
- **pincodes** (id, pincode, city_id, state_id, created_at) -- optional
- **advocate_coverage_areas** (id, advocate_profile_id, state_id, district_id, city_id, police_station_id, court_id, created_at) -- nullable FKs for hierarchy
- **legal_jurisdictions** (id, court_id, state_id, district_id, created_at)

### Legal Taxonomy
- **legal_issues** (id, slug, name_en, name_hi, description, parent_id, sort_order, created_at)
- **practice_areas** (id, slug, name_en, name_hi, created_at)
- **advocate_practice_areas** (advocate_profile_id, practice_area_id, is_primary)
- **milestone_templates** (id, legal_issue_id, name, description, sort_order, suggested_amount_min, suggested_amount_max, created_at)
- **advocate_languages** (advocate_profile_id, language_code)
- **languages** (code, name_en, name_native)

### Requirements & Leads
- **requirements** (id, user_id, legal_issue_id, state_id, district_id, city_id, police_station_id, title, description, urgency, status, budget_min, budget_max, created_at, updated_at, deleted_at)
- **requirement_responses** (id, requirement_id, advocate_profile_id, message, proposed_amount, status, created_at, updated_at)

### Consultations & Cases
- **orders** (id, user_id, advocate_profile_id, order_type, status, total_amount_cents, currency, requirement_id, case_id nullable, created_at, updated_at)
- **consultation_slots** (id, advocate_profile_id, start_at, end_at, is_booked, order_id nullable)
- **cases** (id, order_id, user_id, advocate_profile_id, legal_issue_id, title, description, state_id, district_id, city_id, police_station_id, status, bank_freeze_metadata jsonb nullable, created_at, updated_at, deleted_at)
- **case_milestones** (id, case_id, milestone_template_id, name, description, amount_cents, status, submitted_at, approved_at, released_at, sort_order, created_at, updated_at)

### Bank Freeze Specific (stored in cases.bank_freeze_metadata or separate table)
- **case_bank_freeze_details** (id, case_id, bank_name, branch_name, amount_frozen_cents, transaction_date, cyber_complaint_ack_no, fir_ncr_number, timeline_events jsonb, document_checklist jsonb, created_at, updated_at)

### Payments
- **payment_intents** (id, order_id, case_milestone_id nullable, amount_cents, currency, status, gateway_reference, metadata jsonb, created_at, updated_at)
- **transactions** (id, payment_intent_id, type: charge|refund|payout, amount_cents, status, gateway_response jsonb, created_at)
- **milestone_releases** (id, case_milestone_id, amount_cents, released_at, payout_request_id nullable, transaction_id nullable, created_at)
- **payout_requests** (id, advocate_profile_id, amount_cents, status, gateway_reference, processed_at, created_at, updated_at)
- **payout_batches** (id, payout_request_id, batch_reference, status, created_at)
- **refunds** (id, order_id, payment_intent_id, amount_cents, reason, status, approved_by, processed_at, created_at, updated_at)
- **invoices** (id, order_id, invoice_number, amount_cents, file_url, created_at)
- **fee_breakdowns** (id, order_id, type: platform_commission|tax|advocate_payout, amount_cents, created_at)

### Communication
- **conversations** (id, type, case_id nullable, user_id, advocate_profile_id, created_at, updated_at)
- **conversation_participants** (conversation_id, profile_id, role, joined_at)
- **messages** (id, conversation_id, sender_id FK profiles, content, system_message boolean, read_at, created_at)
- **message_attachments** (id, message_id, file_url, file_name, file_type, created_at)
- **notifications** (id, user_id, type, title, body, data jsonb, read_at, created_at)
- **push_subscriptions** (id, user_id, endpoint, keys jsonb, created_at)

### Documents
- **documents** (id, uploader_id, category, case_id nullable, order_id nullable, file_name, file_path, mime_type, size_bytes, storage_bucket, created_at, updated_at, deleted_at)
- **document_access** (document_id, profile_id, role, granted_at, expires_at)

### Moderation & Operations
- **audit_logs** (id, actor_id, action, resource_type, resource_id, details jsonb, ip, user_agent, created_at)
- **disputes** (id, order_id, case_id nullable, raised_by_id, type, status, description, resolution, resolved_by_id, resolved_at, created_at, updated_at)
- **verification_queue** (id, advocate_profile_id, status, assigned_to_id, reviewed_at, notes, created_at, updated_at)
- **support_tickets** (id, user_id, subject, status, assigned_to_id, created_at, updated_at)
- **ticket_messages** (id, ticket_id, sender_id, message, is_internal, created_at)
- **reviews** (id, order_id, user_id, advocate_profile_id, rating, comment, created_at, updated_at)
- **saved_advocates** (user_id, advocate_profile_id, created_at)

### CMS & Config
- **cms_pages** (id, slug, title, content, locale, published, created_at, updated_at)
- **faqs** (id, category, question, answer, sort_order, locale, created_at, updated_at)
- **legal_issue_categories** (id, slug, name_en, name_hi, parent_id, sort_order)

### Indexes (summary)
- profiles: role, email, phone, deleted_at
- advocate_profiles: verification_status, user_id
- cases: user_id, advocate_profile_id, status, legal_issue_id, state_id
- orders: user_id, advocate_profile_id, status
- payment_intents: order_id, status
- messages: conversation_id, created_at
- audit_logs: actor_id, resource_type, created_at
- Location tables: state_id, district_id, city_id
- conversations: user_id, advocate_profile_id, case_id
- documents: case_id, uploader_id, category
- requirements: user_id, status, legal_issue_id
- RLS on all tables; soft delete where applicable (deleted_at)
```

## RLS Strategy

- **profiles**: Users read/update own row; admin reads all; advocate read own + linked advocate_profile.
- **advocate_profiles**: Public read approved only; advocate read/update own; admin/verification full.
- **cases**: User sees own; advocate sees assigned; admin sees all.
- **orders, payment_intents, transactions**: Same as cases; immutable after completion.
- **messages**: Participants only; admin in dispute mode (via dispute join).
- **documents**: document_access + case/order membership.
- **audit_logs**: Insert only from service role; read for admin only.
- **Location tables**: Read-only for all authenticated; write admin only.

See migration files for exact policy definitions.
