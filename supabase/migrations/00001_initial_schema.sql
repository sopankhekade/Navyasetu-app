-- NyayaSetu Initial Schema
-- Enums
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

CREATE TYPE address_type AS ENUM ('billing', 'office', 'residential');
CREATE TYPE identity_document_type AS ENUM ('aadhaar', 'pan', 'passport');
CREATE TYPE transaction_type AS ENUM ('charge', 'refund', 'payout');

-- Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- States (India)
CREATE TABLE states (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  code text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Districts
CREATE TABLE districts (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  state_id uuid NOT NULL REFERENCES states(id),
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Cities / Talukas
CREATE TABLE cities (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  district_id uuid NOT NULL REFERENCES districts(id),
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Police stations
CREATE TABLE police_stations (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  district_id uuid NOT NULL REFERENCES districts(id),
  city_id uuid REFERENCES cities(id),
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Courts
CREATE TABLE courts (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  state_id uuid NOT NULL REFERENCES states(id),
  district_id uuid REFERENCES districts(id),
  name text NOT NULL,
  type text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Pincodes (optional)
CREATE TABLE pincodes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  pincode text NOT NULL,
  city_id uuid REFERENCES cities(id),
  state_id uuid REFERENCES states(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Profiles (extends auth.users)
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role app_role NOT NULL DEFAULT 'user',
  display_name text,
  full_name text,
  email text,
  phone text,
  avatar_url text,
  locale text NOT NULL DEFAULT 'en',
  kyc_status kyc_status NOT NULL DEFAULT 'none',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE INDEX idx_profiles_role ON profiles(role);
CREATE INDEX idx_profiles_email ON profiles(email);
CREATE INDEX idx_profiles_phone ON profiles(phone);
CREATE INDEX idx_profiles_deleted_at ON profiles(deleted_at) WHERE deleted_at IS NULL;

-- Advocate profiles
CREATE TABLE advocate_profiles (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE,
  bar_council_state_id uuid REFERENCES states(id),
  enrollment_number text,
  years_of_practice int,
  consultation_fee_min int,
  consultation_fee_max int,
  bio text,
  is_online_available boolean NOT NULL DEFAULT true,
  verification_status verification_status NOT NULL DEFAULT 'pending',
  rejection_reason text,
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE INDEX idx_advocate_profiles_user_id ON advocate_profiles(user_id);
CREATE INDEX idx_advocate_profiles_verification ON advocate_profiles(verification_status);
CREATE INDEX idx_advocate_profiles_deleted_at ON advocate_profiles(deleted_at) WHERE deleted_at IS NULL;

-- Addresses
CREATE TABLE addresses (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  profile_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type address_type NOT NULL,
  state_id uuid REFERENCES states(id),
  district_id uuid REFERENCES districts(id),
  city_id uuid REFERENCES cities(id),
  line1 text,
  line2 text,
  pincode text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_addresses_profile_id ON addresses(profile_id);

-- Identity documents
CREATE TABLE identity_documents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  profile_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type identity_document_type NOT NULL,
  document_url text NOT NULL,
  status verification_status NOT NULL DEFAULT 'pending',
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_identity_documents_profile_id ON identity_documents(profile_id);

-- Languages
CREATE TABLE languages (
  code text PRIMARY KEY,
  name_en text NOT NULL,
  name_native text
);

-- Legal issues
CREATE TABLE legal_issues (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  slug text NOT NULL UNIQUE,
  name_en text NOT NULL,
  name_hi text,
  description text,
  parent_id uuid REFERENCES legal_issues(id),
  sort_order int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_legal_issues_parent ON legal_issues(parent_id);
CREATE INDEX idx_legal_issues_slug ON legal_issues(slug);

-- Practice areas
CREATE TABLE practice_areas (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  slug text NOT NULL UNIQUE,
  name_en text NOT NULL,
  name_hi text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Advocate practice areas
CREATE TABLE advocate_practice_areas (
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  practice_area_id uuid NOT NULL REFERENCES practice_areas(id) ON DELETE CASCADE,
  is_primary boolean NOT NULL DEFAULT false,
  PRIMARY KEY (advocate_profile_id, practice_area_id)
);

-- Advocate coverage areas
CREATE TABLE advocate_coverage_areas (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  state_id uuid REFERENCES states(id),
  district_id uuid REFERENCES districts(id),
  city_id uuid REFERENCES cities(id),
  police_station_id uuid REFERENCES police_stations(id),
  court_id uuid REFERENCES courts(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_advocate_coverage_advocate ON advocate_coverage_areas(advocate_profile_id);
CREATE INDEX idx_advocate_coverage_state ON advocate_coverage_areas(state_id);
CREATE INDEX idx_advocate_coverage_district ON advocate_coverage_areas(district_id);

-- Advocate languages
CREATE TABLE advocate_languages (
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  language_code text NOT NULL REFERENCES languages(code) ON DELETE CASCADE,
  PRIMARY KEY (advocate_profile_id, language_code)
);

-- Milestone templates
CREATE TABLE milestone_templates (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  legal_issue_id uuid REFERENCES legal_issues(id),
  name text NOT NULL,
  description text,
  sort_order int NOT NULL DEFAULT 0,
  suggested_amount_min int,
  suggested_amount_max int,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_milestone_templates_legal_issue ON milestone_templates(legal_issue_id);

-- Legal jurisdictions
CREATE TABLE legal_jurisdictions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  court_id uuid NOT NULL REFERENCES courts(id) ON DELETE CASCADE,
  state_id uuid REFERENCES states(id),
  district_id uuid REFERENCES districts(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Requirements (user posts)
CREATE TABLE requirements (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  legal_issue_id uuid REFERENCES legal_issues(id),
  state_id uuid REFERENCES states(id),
  district_id uuid REFERENCES districts(id),
  city_id uuid REFERENCES cities(id),
  police_station_id uuid REFERENCES police_stations(id),
  title text NOT NULL,
  description text,
  urgency text,
  status text NOT NULL DEFAULT 'open',
  budget_min int,
  budget_max int,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE INDEX idx_requirements_user_id ON requirements(user_id);
CREATE INDEX idx_requirements_status ON requirements(status);
CREATE INDEX idx_requirements_legal_issue ON requirements(legal_issue_id);
CREATE INDEX idx_requirements_state ON requirements(state_id);

-- Requirement responses
CREATE TABLE requirement_responses (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  requirement_id uuid NOT NULL REFERENCES requirements(id) ON DELETE CASCADE,
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  message text,
  proposed_amount int,
  status text NOT NULL DEFAULT 'sent',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_requirement_responses_requirement ON requirement_responses(requirement_id);
CREATE INDEX idx_requirement_responses_advocate ON requirement_responses(advocate_profile_id);

-- Orders
CREATE TABLE orders (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  order_type order_type NOT NULL,
  status order_status NOT NULL DEFAULT 'draft',
  total_amount_cents int NOT NULL DEFAULT 0,
  currency text NOT NULL DEFAULT 'INR',
  requirement_id uuid REFERENCES requirements(id),
  case_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_advocate_id ON orders(advocate_profile_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_created_at ON orders(created_at);

-- Consultation slots
CREATE TABLE consultation_slots (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  start_at timestamptz NOT NULL,
  end_at timestamptz NOT NULL,
  is_booked boolean NOT NULL DEFAULT false,
  order_id uuid REFERENCES orders(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_consultation_slots_advocate ON consultation_slots(advocate_profile_id);
CREATE INDEX idx_consultation_slots_start ON consultation_slots(start_at);

-- Cases
CREATE TABLE cases (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid REFERENCES orders(id),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  legal_issue_id uuid REFERENCES legal_issues(id),
  title text NOT NULL,
  description text,
  state_id uuid REFERENCES states(id),
  district_id uuid REFERENCES districts(id),
  city_id uuid REFERENCES cities(id),
  police_station_id uuid REFERENCES police_stations(id),
  status case_status NOT NULL DEFAULT 'lead',
  bank_freeze_metadata jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

ALTER TABLE orders ADD CONSTRAINT fk_orders_case FOREIGN KEY (case_id) REFERENCES cases(id);
CREATE INDEX idx_cases_user_id ON cases(user_id);
CREATE INDEX idx_cases_advocate_id ON cases(advocate_profile_id);
CREATE INDEX idx_cases_status ON cases(status);
CREATE INDEX idx_cases_legal_issue ON cases(legal_issue_id);
CREATE INDEX idx_cases_state ON cases(state_id);

-- Case bank freeze details
CREATE TABLE case_bank_freeze_details (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_id uuid NOT NULL UNIQUE REFERENCES cases(id) ON DELETE CASCADE,
  bank_name text,
  branch_name text,
  amount_frozen_cents bigint,
  transaction_date date,
  cyber_complaint_ack_no text,
  fir_ncr_number text,
  timeline_events jsonb,
  document_checklist jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Case milestones
CREATE TABLE case_milestones (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_id uuid NOT NULL REFERENCES cases(id) ON DELETE CASCADE,
  milestone_template_id uuid REFERENCES milestone_templates(id),
  name text NOT NULL,
  description text,
  amount_cents int NOT NULL,
  status milestone_status NOT NULL DEFAULT 'pending',
  submitted_at timestamptz,
  approved_at timestamptz,
  released_at timestamptz,
  sort_order int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_case_milestones_case ON case_milestones(case_id);
CREATE INDEX idx_case_milestones_status ON case_milestones(status);

-- Payment intents
CREATE TABLE payment_intents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  case_milestone_id uuid REFERENCES case_milestones(id) ON DELETE SET NULL,
  amount_cents int NOT NULL,
  currency text NOT NULL DEFAULT 'INR',
  status payment_intent_status NOT NULL DEFAULT 'created',
  gateway_reference text,
  metadata jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_payment_intents_order ON payment_intents(order_id);
CREATE INDEX idx_payment_intents_status ON payment_intents(status);

-- Transactions
CREATE TABLE transactions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  payment_intent_id uuid NOT NULL REFERENCES payment_intents(id) ON DELETE CASCADE,
  type transaction_type NOT NULL,
  amount_cents int NOT NULL,
  status text NOT NULL,
  gateway_response jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_transactions_payment_intent ON transactions(payment_intent_id);

-- Milestone releases
CREATE TABLE milestone_releases (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_milestone_id uuid NOT NULL REFERENCES case_milestones(id) ON DELETE CASCADE,
  amount_cents int NOT NULL,
  released_at timestamptz NOT NULL DEFAULT now(),
  payout_request_id uuid,
  transaction_id uuid REFERENCES transactions(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Payout requests
CREATE TABLE payout_requests (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  amount_cents int NOT NULL,
  status payout_request_status NOT NULL DEFAULT 'pending',
  gateway_reference text,
  processed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE milestone_releases ADD CONSTRAINT fk_milestone_releases_payout FOREIGN KEY (payout_request_id) REFERENCES payout_requests(id);
CREATE INDEX idx_payout_requests_advocate ON payout_requests(advocate_profile_id);
CREATE INDEX idx_payout_requests_status ON payout_requests(status);

-- Payout batches
CREATE TABLE payout_batches (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  payout_request_id uuid NOT NULL REFERENCES payout_requests(id) ON DELETE CASCADE,
  batch_reference text,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Refunds
CREATE TABLE refunds (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  payment_intent_id uuid REFERENCES payment_intents(id),
  amount_cents int NOT NULL,
  reason text,
  status text NOT NULL DEFAULT 'pending',
  approved_by uuid REFERENCES profiles(id),
  processed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_refunds_order ON refunds(order_id);

-- Invoices
CREATE TABLE invoices (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  invoice_number text NOT NULL UNIQUE,
  amount_cents int NOT NULL,
  file_url text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_invoices_order ON invoices(order_id);

-- Fee breakdowns
CREATE TABLE fee_breakdowns (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  type text NOT NULL,
  amount_cents int NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Conversations
CREATE TABLE conversations (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  type conversation_type NOT NULL,
  case_id uuid REFERENCES cases(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX idx_conversations_direct ON conversations(user_id, advocate_profile_id) WHERE type = 'direct';
CREATE INDEX idx_conversations_case ON conversations(case_id) WHERE case_id IS NOT NULL;
CREATE INDEX idx_conversations_user ON conversations(user_id);
CREATE INDEX idx_conversations_advocate ON conversations(advocate_profile_id);

-- Messages
CREATE TABLE messages (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id uuid NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
  sender_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  content text NOT NULL,
  system_message boolean NOT NULL DEFAULT false,
  read_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_messages_conversation ON messages(conversation_id);
CREATE INDEX idx_messages_created ON messages(conversation_id, created_at);

-- Message attachments
CREATE TABLE message_attachments (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  message_id uuid NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
  file_url text NOT NULL,
  file_name text,
  file_type text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Notifications
CREATE TABLE notifications (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type text NOT NULL,
  title text NOT NULL,
  body text,
  data jsonb,
  read_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read_at ON notifications(user_id, read_at);

-- Push subscriptions
CREATE TABLE push_subscriptions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  endpoint text NOT NULL,
  keys jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_push_subscriptions_user ON push_subscriptions(user_id);

-- Documents
CREATE TABLE documents (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  uploader_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  category document_category NOT NULL,
  case_id uuid REFERENCES cases(id) ON DELETE CASCADE,
  order_id uuid REFERENCES orders(id) ON DELETE CASCADE,
  file_name text NOT NULL,
  file_path text NOT NULL,
  mime_type text,
  size_bytes bigint,
  storage_bucket text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE INDEX idx_documents_uploader ON documents(uploader_id);
CREATE INDEX idx_documents_case ON documents(case_id);
CREATE INDEX idx_documents_category ON documents(category);

-- Document access
CREATE TABLE document_access (
  document_id uuid NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  role text NOT NULL,
  granted_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  PRIMARY KEY (document_id, profile_id)
);

-- Audit logs
CREATE TABLE audit_logs (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  actor_id uuid REFERENCES profiles(id) ON DELETE SET NULL,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id text,
  details jsonb,
  ip inet,
  user_agent text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_logs_actor ON audit_logs(actor_id);
CREATE INDEX idx_audit_logs_resource ON audit_logs(resource_type, resource_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at);

-- Disputes
CREATE TABLE disputes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid REFERENCES orders(id) ON DELETE CASCADE,
  case_id uuid REFERENCES cases(id) ON DELETE CASCADE,
  raised_by_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type dispute_type NOT NULL,
  status dispute_status NOT NULL DEFAULT 'open',
  description text NOT NULL,
  resolution text,
  resolved_by_id uuid REFERENCES profiles(id),
  resolved_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_disputes_order ON disputes(order_id);
CREATE INDEX idx_disputes_case ON disputes(case_id);
CREATE INDEX idx_disputes_status ON disputes(status);

-- Verification queue
CREATE TABLE verification_queue (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  status verification_status NOT NULL DEFAULT 'pending',
  assigned_to_id uuid REFERENCES profiles(id),
  reviewed_at timestamptz,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_verification_queue_advocate ON verification_queue(advocate_profile_id);
CREATE INDEX idx_verification_queue_status ON verification_queue(status);

-- Support tickets
CREATE TABLE support_tickets (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  subject text NOT NULL,
  status text NOT NULL DEFAULT 'open',
  assigned_to_id uuid REFERENCES profiles(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Ticket messages
CREATE TABLE ticket_messages (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  ticket_id uuid NOT NULL REFERENCES support_tickets(id) ON DELETE CASCADE,
  sender_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  message text NOT NULL,
  is_internal boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Reviews
CREATE TABLE reviews (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  rating int NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_reviews_advocate ON reviews(advocate_profile_id);
CREATE INDEX idx_reviews_order ON reviews(order_id);

-- Saved advocates
CREATE TABLE saved_advocates (
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  advocate_profile_id uuid NOT NULL REFERENCES advocate_profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, advocate_profile_id)
);

-- CMS pages
CREATE TABLE cms_pages (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  slug text NOT NULL,
  title text NOT NULL,
  content text,
  locale text NOT NULL DEFAULT 'en',
  published boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX idx_cms_pages_slug_locale ON cms_pages(slug, locale);

-- FAQs
CREATE TABLE faqs (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  category text,
  question text NOT NULL,
  answer text NOT NULL,
  sort_order int NOT NULL DEFAULT 0,
  locale text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- updated_at trigger
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at to key tables
CREATE TRIGGER profiles_updated_at BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER advocate_profiles_updated_at BEFORE UPDATE ON advocate_profiles FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER cases_updated_at BEFORE UPDATE ON cases FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER orders_updated_at BEFORE UPDATE ON orders FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER payment_intents_updated_at BEFORE UPDATE ON payment_intents FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
