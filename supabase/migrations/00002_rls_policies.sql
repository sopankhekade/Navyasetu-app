-- RLS: Enable on all tenant-scoped tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE advocate_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE identity_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE requirement_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE consultation_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE cases ENABLE ROW LEVEL SECURITY;
ALTER TABLE case_milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE case_bank_freeze_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_intents ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE milestone_releases ENABLE ROW LEVEL SECURITY;
ALTER TABLE payout_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE refunds ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE document_access ENABLE ROW LEVEL SECURITY;
ALTER TABLE disputes ENABLE ROW LEVEL SECURITY;
ALTER TABLE verification_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE support_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE saved_advocates ENABLE ROW LEVEL SECURITY;
ALTER TABLE advocate_coverage_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE advocate_practice_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE advocate_languages ENABLE ROW LEVEL SECURITY;

-- Location & taxonomy: read for authenticated, write for admin (handled in app or separate admin policy)
ALTER TABLE states ENABLE ROW LEVEL SECURITY;
ALTER TABLE districts ENABLE ROW LEVEL SECURITY;
ALTER TABLE cities ENABLE ROW LEVEL SECURITY;
ALTER TABLE police_stations ENABLE ROW LEVEL SECURITY;
ALTER TABLE courts ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_issues ENABLE ROW LEVEL SECURITY;
ALTER TABLE practice_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE milestone_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE languages ENABLE ROW LEVEL SECURITY;

-- Audit: insert from service; read for admin only
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- CMS/FAQs: read for all authenticated
ALTER TABLE cms_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE faqs ENABLE ROW LEVEL SECURITY;

-- Helper: current user's role
CREATE OR REPLACE FUNCTION auth.user_role()
RETURNS app_role AS $$
  SELECT role FROM public.profiles WHERE id = auth.uid()
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Helper: is admin (admin or super_admin)
CREATE OR REPLACE FUNCTION auth.is_admin()
RETURNS boolean AS $$
  SELECT auth.user_role() IN ('admin', 'super_admin')
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Helper: is verification
CREATE OR REPLACE FUNCTION auth.is_verification()
RETURNS boolean AS $$
  SELECT auth.user_role() IN ('verification', 'super_admin', 'admin')
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Profiles: own row read/update
CREATE POLICY profiles_select_own ON profiles FOR SELECT USING (id = auth.uid());
CREATE POLICY profiles_update_own ON profiles FOR UPDATE USING (id = auth.uid());
CREATE POLICY profiles_admin_select ON profiles FOR SELECT USING (auth.is_admin());
CREATE POLICY profiles_insert ON profiles FOR INSERT WITH CHECK (id = auth.uid());

-- Advocate profiles: public read approved only; advocate own; admin/verification all
CREATE POLICY advocate_profiles_public ON advocate_profiles FOR SELECT
  USING (verification_status = 'approved' AND deleted_at IS NULL);
CREATE POLICY advocate_profiles_own ON advocate_profiles FOR ALL
  USING (user_id = auth.uid());
CREATE POLICY advocate_profiles_admin ON advocate_profiles FOR ALL
  USING (auth.is_admin());
CREATE POLICY advocate_profiles_verification ON advocate_profiles FOR SELECT
  USING (auth.is_verification());

-- Addresses
CREATE POLICY addresses_own ON addresses FOR ALL USING (profile_id = auth.uid());
CREATE POLICY addresses_admin ON addresses FOR SELECT USING (auth.is_admin());

-- Identity documents
CREATE POLICY identity_documents_own ON identity_documents FOR ALL USING (profile_id = auth.uid());
CREATE POLICY identity_documents_verification ON identity_documents FOR SELECT USING (auth.is_verification());

-- Location & taxonomy: read all for authenticated
CREATE POLICY states_select ON states FOR SELECT TO authenticated USING (true);
CREATE POLICY districts_select ON districts FOR SELECT TO authenticated USING (true);
CREATE POLICY cities_select ON cities FOR SELECT TO authenticated USING (true);
CREATE POLICY police_stations_select ON police_stations FOR SELECT TO authenticated USING (true);
CREATE POLICY courts_select ON courts FOR SELECT TO authenticated USING (true);
CREATE POLICY legal_issues_select ON legal_issues FOR SELECT TO authenticated USING (true);
CREATE POLICY practice_areas_select ON practice_areas FOR SELECT TO authenticated USING (true);
CREATE POLICY milestone_templates_select ON milestone_templates FOR SELECT TO authenticated USING (true);
CREATE POLICY languages_select ON languages FOR SELECT TO authenticated USING (true);

-- Requirements
CREATE POLICY requirements_own ON requirements FOR ALL USING (user_id = auth.uid());
CREATE POLICY requirements_advocate ON requirements FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.user_id = auth.uid() AND ap.verification_status = 'approved')
);
CREATE POLICY requirements_admin ON requirements FOR SELECT USING (auth.is_admin());

-- Requirement responses
CREATE POLICY requirement_responses_requirement_owner ON requirement_responses FOR SELECT
  USING (EXISTS (SELECT 1 FROM requirements r WHERE r.id = requirement_responses.requirement_id AND r.user_id = auth.uid()));
CREATE POLICY requirement_responses_advocate ON requirement_responses FOR ALL
  USING (EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = requirement_responses.advocate_profile_id AND ap.user_id = auth.uid()));
CREATE POLICY requirement_responses_admin ON requirement_responses FOR ALL USING (auth.is_admin());

-- Orders: user and advocate see own
CREATE POLICY orders_user ON orders FOR ALL USING (user_id = auth.uid());
CREATE POLICY orders_advocate ON orders FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = orders.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY orders_admin ON orders FOR ALL USING (auth.is_admin());

-- Consultation slots
CREATE POLICY consultation_slots_advocate ON consultation_slots FOR ALL
  USING (EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = consultation_slots.advocate_profile_id AND ap.user_id = auth.uid()));
CREATE POLICY consultation_slots_user ON consultation_slots FOR SELECT
  USING (EXISTS (SELECT 1 FROM orders o WHERE o.id = consultation_slots.order_id AND o.user_id = auth.uid()));

-- Cases
CREATE POLICY cases_user ON cases FOR ALL USING (user_id = auth.uid());
CREATE POLICY cases_advocate ON cases FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = cases.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY cases_admin ON cases FOR ALL USING (auth.is_admin());

-- Case milestones (via case ownership)
CREATE POLICY case_milestones_via_case ON case_milestones FOR ALL USING (
  EXISTS (SELECT 1 FROM cases c WHERE c.id = case_milestones.case_id AND (c.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = c.advocate_profile_id AND ap.user_id = auth.uid())))
);
CREATE POLICY case_milestones_admin ON case_milestones FOR ALL USING (auth.is_admin());

-- Case bank freeze details
CREATE POLICY case_bank_freeze_via_case ON case_bank_freeze_details FOR ALL USING (
  EXISTS (SELECT 1 FROM cases c WHERE c.id = case_bank_freeze_details.case_id AND (c.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = c.advocate_profile_id AND ap.user_id = auth.uid())))
);
CREATE POLICY case_bank_freeze_admin ON case_bank_freeze_details FOR ALL USING (auth.is_admin());

-- Payment intents (via order)
CREATE POLICY payment_intents_via_order ON payment_intents FOR ALL USING (
  EXISTS (SELECT 1 FROM orders o WHERE o.id = payment_intents.order_id AND (o.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = o.advocate_profile_id AND ap.user_id = auth.uid())))
);
CREATE POLICY payment_intents_admin ON payment_intents FOR ALL USING (auth.is_admin());

-- Transactions (via payment_intent -> order)
CREATE POLICY transactions_via_intent ON transactions FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM payment_intents pi
    JOIN orders o ON o.id = pi.order_id
    WHERE pi.id = transactions.payment_intent_id
    AND (o.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = o.advocate_profile_id AND ap.user_id = auth.uid()))
  )
);
CREATE POLICY transactions_admin ON transactions FOR ALL USING (auth.is_admin());

-- Milestone releases, payout_requests: advocate own + admin
CREATE POLICY milestone_releases_advocate ON milestone_releases FOR SELECT USING (
  EXISTS (SELECT 1 FROM case_milestones cm JOIN cases c ON c.id = cm.case_id JOIN advocate_profiles ap ON ap.id = c.advocate_profile_id WHERE cm.id = milestone_releases.case_milestone_id AND ap.user_id = auth.uid())
);
CREATE POLICY payout_requests_own ON payout_requests FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = payout_requests.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY payout_requests_admin ON payout_requests FOR ALL USING (auth.is_admin());
CREATE POLICY milestone_releases_admin ON milestone_releases FOR ALL USING (auth.is_admin());

-- Refunds: order owner + admin
CREATE POLICY refunds_via_order ON refunds FOR ALL USING (
  EXISTS (SELECT 1 FROM orders o WHERE o.id = refunds.order_id AND o.user_id = auth.uid())
);
CREATE POLICY refunds_admin ON refunds FOR ALL USING (auth.is_admin());

-- Conversations: participants only
CREATE POLICY conversations_user ON conversations FOR ALL USING (user_id = auth.uid());
CREATE POLICY conversations_advocate ON conversations FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = conversations.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY conversations_admin ON conversations FOR SELECT USING (auth.is_admin());

-- Messages: via conversation
CREATE POLICY messages_via_conversation ON messages FOR ALL USING (
  EXISTS (
    SELECT 1 FROM conversations c
    WHERE c.id = messages.conversation_id
    AND (c.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = c.advocate_profile_id AND ap.user_id = auth.uid()))
  )
);
CREATE POLICY messages_admin ON messages FOR SELECT USING (auth.is_admin());

-- Message attachments
CREATE POLICY message_attachments_via_message ON message_attachments FOR ALL USING (
  EXISTS (SELECT 1 FROM messages m JOIN conversations c ON c.id = m.conversation_id WHERE m.id = message_attachments.message_id AND (c.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = c.advocate_profile_id AND ap.user_id = auth.uid()))
);

-- Notifications
CREATE POLICY notifications_own ON notifications FOR ALL USING (user_id = auth.uid());

-- Documents: uploader + document_access
CREATE POLICY documents_uploader ON documents FOR ALL USING (uploader_id = auth.uid());
CREATE POLICY documents_access ON documents FOR SELECT USING (
  EXISTS (SELECT 1 FROM document_access da WHERE da.document_id = documents.id AND da.profile_id = auth.uid() AND (da.expires_at IS NULL OR da.expires_at > now()))
);
CREATE POLICY documents_case_participant ON documents FOR SELECT USING (
  case_id IS NOT NULL AND EXISTS (
    SELECT 1 FROM cases c WHERE c.id = documents.case_id AND (c.user_id = auth.uid() OR EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = c.advocate_profile_id AND ap.user_id = auth.uid()))
  )
);
CREATE POLICY documents_admin ON documents FOR ALL USING (auth.is_admin());

-- Document access
CREATE POLICY document_access_grantees ON document_access FOR ALL USING (profile_id = auth.uid());
CREATE POLICY document_access_doc_owner ON document_access FOR ALL USING (
  EXISTS (SELECT 1 FROM documents d WHERE d.id = document_access.document_id AND d.uploader_id = auth.uid())
);

-- Audit logs: insert from service role; read admin only (no INSERT policy for authenticated – use service role)
CREATE POLICY audit_logs_admin_read ON audit_logs FOR SELECT USING (auth.is_admin());

-- Disputes
CREATE POLICY disputes_raised ON disputes FOR SELECT USING (raised_by_id = auth.uid());
CREATE POLICY disputes_order_user ON disputes FOR SELECT USING (
  EXISTS (SELECT 1 FROM orders o WHERE o.id = disputes.order_id AND o.user_id = auth.uid())
);
CREATE POLICY disputes_case_advocate ON disputes FOR SELECT USING (
  EXISTS (SELECT 1 FROM cases c JOIN advocate_profiles ap ON ap.id = c.advocate_profile_id WHERE c.id = disputes.case_id AND ap.user_id = auth.uid())
);
CREATE POLICY disputes_admin ON disputes FOR ALL USING (auth.is_admin());

-- Verification queue
CREATE POLICY verification_queue_advocate ON verification_queue FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = verification_queue.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY verification_queue_team ON verification_queue FOR ALL USING (auth.is_verification());

-- Support tickets
CREATE POLICY support_tickets_own ON support_tickets FOR ALL USING (user_id = auth.uid());
CREATE POLICY support_tickets_admin ON support_tickets FOR ALL USING (auth.is_admin());

-- Ticket messages
CREATE POLICY ticket_messages_via_ticket ON ticket_messages FOR ALL USING (
  EXISTS (SELECT 1 FROM support_tickets t WHERE t.id = ticket_messages.ticket_id AND (t.user_id = auth.uid() OR t.assigned_to_id = auth.uid()))
);
CREATE POLICY ticket_messages_admin ON ticket_messages FOR ALL USING (auth.is_admin());

-- Reviews: public read for approved advocates; user/advocate own
CREATE POLICY reviews_public ON reviews FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = reviews.advocate_profile_id AND ap.verification_status = 'approved')
);
CREATE POLICY reviews_user ON reviews FOR ALL USING (user_id = auth.uid());
CREATE POLICY reviews_advocate ON reviews FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = reviews.advocate_profile_id AND ap.user_id = auth.uid())
);

-- Saved advocates
CREATE POLICY saved_advocates_own ON saved_advocates FOR ALL USING (user_id = auth.uid());

-- Advocate coverage / practice / languages (via advocate profile)
CREATE POLICY advocate_coverage_own ON advocate_coverage_areas FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_coverage_areas.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY advocate_coverage_public ON advocate_coverage_areas FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_coverage_areas.advocate_profile_id AND ap.verification_status = 'approved' AND ap.deleted_at IS NULL)
);
CREATE POLICY advocate_practice_own ON advocate_practice_areas FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_practice_areas.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY advocate_practice_public ON advocate_practice_areas FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_practice_areas.advocate_profile_id AND ap.verification_status = 'approved' AND ap.deleted_at IS NULL)
);
CREATE POLICY advocate_languages_own ON advocate_languages FOR ALL USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_languages.advocate_profile_id AND ap.user_id = auth.uid())
);
CREATE POLICY advocate_languages_public ON advocate_languages FOR SELECT USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_languages.advocate_profile_id AND ap.verification_status = 'approved' AND ap.deleted_at IS NULL)
);

-- CMS & FAQs: read for authenticated
CREATE POLICY cms_pages_select ON cms_pages FOR SELECT TO authenticated USING (published = true);
CREATE POLICY faqs_select ON faqs FOR SELECT TO authenticated USING (true);
