# NyayaSetu — Solution Architecture

## 1. Overview

NyayaSetu is a PAN-India legal-services marketplace PWA connecting users with verified advocates. The system is trust-first, compliance-friendly, and built for milestone-based payments (no illegal wallet).

### Core Principles
- **Trust-first**: Verification, ratings, audit logs, transparent milestones
- **Compliance**: No wallet; payment intents → escrow abstraction → release on approval
- **Mobile-first**: PWA with offline fallback, install prompt, push notifications
- **Multi-tenant**: Public, User, Advocate, Admin, Verification, Support roles
- **Scalable**: Modular backend, abstract payment layer, location DB, i18n-ready

---

## 2. High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           CLIENT (PWA)                                       │
│  Next.js App Router │ Tailwind │ shadcn/ui │ TanStack Query │ RHF + Zod     │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                    BOUNDARY (Server Actions / API Routes)                     │
│  Auth middleware │ RBAC │ Rate limit │ Validation │ Audit hooks              │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         SUPABASE LAYER                                       │
│  Auth (Email/Phone OTP, OAuth) │ Postgres │ Storage │ Realtime │ Edge Fns   │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│  PostgreSQL (RLS) │ Storage (signed URLs) │ Realtime (chat, notifications)   │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. User Roles & Permissions

| Role                | Code            | Scope |
|---------------------|-----------------|-------|
| Public visitor      | `public`        | Landing, search (read-only), advocate profiles |
| Registered user     | `user`          | Full user app: book, hire, chat, documents, payments |
| Verified advocate   | `advocate`      | Leads, cases, earnings, profile, withdrawals |
| Advocate assistant  | `advocate_junior` | Assigned cases only, no payout |
| Admin               | `admin`         | Dashboard, users, disputes, CMS, locations |
| Super admin         | `super_admin`   | All admin + roles, verification team, config |
| Verification team   | `verification` | Advocate verification queue, document review |
| Support agent       | `support`       | Tickets, read-only case/chat in dispute mode |

Role hierarchy and permission checks are enforced in middleware and RLS.

---

## 4. Core Domains

### 4.1 Identity & Profiles
- **auth.users**: Supabase managed
- **profiles**: id, role, display_name, avatar_url, phone, locale, kyc_status, etc.
- **advocate_profiles**: Extended profile for advocates (bar council, practice areas, coverage, fees)
- **addresses**, **identity_documents**: User/advocate KYC and addresses

### 4.2 Location (India)
- **states** → **districts** → **cities** (talukas)
- **police_stations**, **courts**, **pincodes** (optional)
- **advocate_coverage_areas**: Which locations an advocate serves
- **legal_jurisdictions**: Court/jurisdiction mapping
- Seed: CSV/JSON import scripts + admin UI for sync

### 4.3 Legal Taxonomy
- **legal_issues** (e.g. Bank account freeze, Cybercrime, Property dispute)
- **practice_areas**: Advocate ↔ practice_areas (many-to-many)
- **milestone_templates**: Per issue type (e.g. bank freeze: consultation, doc review, bank rep, etc.)

### 4.4 Marketplace
- **requirements** / **leads**: User posts requirement; advocates respond or get matched
- **consultations**: One-off paid consultation booking
- **cases**: Hired advocate for a case with milestones
- **case_milestones**: Per-case milestones (amount, status, release)

### 4.5 Payments (Abstract Layer)
- **orders**: Consultation or case order
- **payment_intents**: Gateway-agnostic (Razorpay-ready) intent per order/milestone
- **transactions**: Record of success/failure
- **milestone_releases**: Client approval → release to settlement
- **payout_requests**, **payout_batches**: Advocate withdrawal flow
- **refunds**: Refund requests and processing
- **invoices**, **receipts**: Generated documents
- No wallet balance; all money flow via intents and releases

### 4.6 Communication
- **conversations**: User–advocate or case-scoped
- **messages**: Realtime; system messages for status
- **notifications**: In-app + push (via service worker)
- **support_tickets**: Admin/support

### 4.7 Documents
- **documents**: Metadata; file in Supabase Storage
- **document_access**: Role/case-based; signed URLs
- Buckets: `advocate-documents`, `case-documents`, `user-documents`, `kyc`

### 4.8 Moderation & Operations
- **audit_logs**: Sensitive actions (login, payment, verification, admin)
- **disputes**: Case/payment disputes; admin resolution
- **flagged_accounts**, **content_moderation**: Safety
- **verification_queue**: Advocate verification workflow

---

## 5. Security Model

- **Auth**: Supabase Auth (email OTP, phone OTP, optional OAuth)
- **RBAC**: `profiles.role` + optional `permissions` table for fine-grained
- **RLS**: Every table has policies by role (user sees own data; advocate sees own/assigned; admin by scope)
- **Storage**: Private buckets; signed URLs with expiry; RLS on document metadata
- **Audit**: All sensitive actions write to `audit_logs` (who, what, when, resource)
- **Rate limiting**: API/action level (e.g. login, search, upload)
- **Input**: Zod on all server actions; parameterized queries only
- **PII**: Masking in logs and admin UI where appropriate
- **Financial**: Immutable transaction records; soft delete only on non-financial entities

---

## 6. Payment Flow (Milestone-Based)

1. **Consultation**: User pays → payment_intent (single) → on success → transaction → order complete → advocate earnings entry.
2. **Case hire**: User creates case → milestones defined → payment_intent per milestone (or one combined with allocations).
3. **Release**: Client marks milestone complete → milestone_release record → payout_requests / payout_batches for advocate.
4. **Dispute**: Admin can hold release; dispute resolved → release or refund.
5. **Refund**: Refund request → admin/support → refund record → gateway refund (abstract).

No wallet: funds go “order → intent → gateway → release to advocate / refund to user”.

---

## 7. PWA Strategy

- **Manifest**: name, short_name, theme_color, icons, start_url, display: standalone
- **Service worker**: Workbox/next-pwa; cache static + API fallback; offline page
- **Install prompt**: Custom UI when beforeinstallprompt fires
- **Push**: Supabase or FCM; subscribe in client; backend sends via gateway
- **Shortcuts**: Hire advocate, My cases, Emergency help, My documents

---

## 8. Observability & Analytics

- **Audit logs**: Stored in DB; admin viewer
- **Error logging**: Client and server hooks → external service (e.g. Sentry) or Supabase
- **Analytics events**: Funnel (signup, search, book, hire, payout), GMV, dispute rate, etc. — event table or analytics provider
- **Admin dashboard**: KPIs from same data

---

## 9. Scaling Readiness

- **Mobile apps**: Same API/Server Actions; React Native or wrapper later
- **i18n**: next-intl or similar; locale in profile and DB
- **AI**: Legal assistant as separate service calling same auth/cases
- **Court integrations**: New module with court entity and sync jobs
- **E-sign**: Integrate e-sign provider; store result in documents
- **Video**: Third-party (e.g. Daily.co) linked to consultation/case
- **Enterprise**: B2B roles and “legal desk” entities; same payment abstraction

---

## 10. Folder Structure (Logical)

```
/app                    # App Router
  /(public)             # Landing, search, advocate profile
  /(auth)               # Login, signup, OTP
  /(user)               # User dashboard, cases, payments, documents
  /(advocate)           # Advocate onboarding, dashboard, leads, earnings
  /(admin)              # Admin panel
  /api                  # Webhooks, health, push
/components             # Shared + domain components
/lib                    # Supabase client, auth, payment abstraction, location
/hooks                  # TanStack Query, form, UI
/types                  # Shared TS types
/supabase
  /migrations           # SQL migrations
  /seed                 # Seed SQL + scripts
  /functions            # Edge functions (optional)
/public                 # Static, PWA manifest, icons
/docs                   # Architecture, wireframes
```

Next: **Database schema** (see `docs/DATABASE_SCHEMA.md` and `supabase/migrations/`).
