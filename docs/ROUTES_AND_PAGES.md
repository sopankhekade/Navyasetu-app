# NyayaSetu — Routes & Pages

## Public (no auth)
- `/` — Landing
- `/search` — Advocate search (filters: issue, state, district, city, language, fee, rating)
- `/advocate/[id]` — Public advocate profile (SEO)
- `/emergency` — Emergency legal help wizard (bank freeze flow)
- `/help` — Help center
- `/about` — About (CMS)
- `/privacy` — Privacy (CMS)
- `/terms` — Terms (CMS)
- `/offline` — PWA offline fallback

## Auth
- `/login` — Login (email/phone OTP)
- `/signup` — Sign up
- `/verify-otp` — OTP verification
- `/forgot-password` — Forgot password

## User app (`/dashboard` or `/u`)
- `/dashboard` — User home (cases summary, quick actions)
- `/dashboard/cases` — Case list
- `/dashboard/cases/[id]` — Case detail (timeline, milestones, chat, documents)
- `/dashboard/consultations` — Consultation bookings
- `/dashboard/payments` — Payments, invoices
- `/dashboard/documents` — Document vault
- `/dashboard/saved` — Saved advocates
- `/dashboard/profile` — Profile, KYC, address
- `/dashboard/notifications` — Notifications
- `/dashboard/reviews` — My reviews
- `/dashboard/disputes` — Dispute requests
- `/book/[advocateId]` — Book consultation or start hire flow
- `/requirement/post` — Post requirement

## Advocate app (`/advocate`)
- `/advocate/onboarding` — Multi-step onboarding
- `/advocate/dashboard` — Leads, cases summary, earnings summary
- `/advocate/leads` — Leads inbox
- `/advocate/cases` — Case board
- `/advocate/cases/[id]` — Case detail
- `/advocate/earnings` — Earnings, payout requests
- `/advocate/profile` — Edit profile, availability, coverage
- `/advocate/notifications` — Notifications
- `/advocate/reviews` — Reviews
- `/advocate/verification` — Verification status

## Admin (`/admin`)
- `/admin` — Dashboard KPIs
- `/admin/login` — Admin login
- `/admin/users` — User management
- `/admin/advocates` — Advocate list
- `/admin/verification` — Verification queue
- `/admin/disputes` — Dispute management
- `/admin/payments` — Payment release, refunds
- `/admin/locations` — States, districts, cities, courts
- `/admin/cms` — CMS pages, FAQs
- `/admin/support` — Support tickets
- `/admin/audit` — Audit logs
- `/admin/reports` — Reports, exports

## API routes
- `/api/health` — Health check
- `/api/webhooks/razorpay` — Payment webhook (abstract)
- `/api/push-subscribe` — Push subscription
- `/api/upload` — Signed upload (or use Supabase client direct)
