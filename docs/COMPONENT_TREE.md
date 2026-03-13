# NyayaSetu — Component Tree

## Layout & shell
- `AppShell` — Main layout (header, nav, footer)
- `Header` — Logo, nav, auth buttons / user menu
- `MobileNav` — Bottom or drawer nav for mobile
- `Footer` — Links, locale, install prompt
- `Sidebar` — Dashboard sidebar (user/advocate/admin)

## UI primitives (shadcn-based)
- Button, Input, Label, Select, Checkbox, RadioGroup
- Card, Badge, Avatar, Skeleton
- Dialog, Sheet, DropdownMenu, Tabs
- Table (TanStack Table wrapper)
- Form (RHF + Zod)
- Toast (Sonner)
- Alert, AlertDialog

## Domain components

### Landing & search
- `Hero` — Hero section with CTA
- `SearchBar` — Issue, location, filters
- `AdvocateCard` — Card for search results
- `AdvocateCardSkeleton`
- `FilterSheet` — Mobile filter drawer
- `LocationSelector` — Hierarchical state → district → city
- `LegalIssueChips` — Issue type selector

### Advocate profile
- `AdvocateProfileHeader` — Name, photo, verification badge, rating
- `PracticeAreas` — Practice area tags
- `CoverageAreas` — States/districts served
- `FeeDisplay` — Consultation fee range
- `AvailabilityCta` — “Book consultation” / “Hire”
- `ReviewsList` — Reviews with pagination

### Emergency / intake
- `EmergencyWizard` — Stepper for bank freeze
- `WizardStepReason` — Reason intake
- `WizardStepLocation` — State, district, police station
- `WizardStepBankDetails` — Bank, amount, dates
- `WizardStepDocuments` — Upload checklist
- `DocumentChecklist` — Suggested docs

### User dashboard
- `CaseCard` — Case summary card
- `CaseTimeline` — Milestone timeline
- `MilestoneCard` — Approve / view
- `PaymentCard` — Order, amount, status
- `DocumentVaultList` — Documents with access
- `ConversationThread` — Chat UI
- `MessageBubble` — Single message
- `NotificationList` — Notifications

### Advocate
- `LeadCard` — Lead with respond CTA
- `CaseBoard` — Kanban-style (lead, hired, in progress, done)
- `EarningsSummary` — Total, pending, withdrawn
- `PayoutRequestForm` — Request withdrawal
- `SlotPicker` — Availability slots
- `CoverageEditor` — Add/remove coverage areas

### Admin
- `VerificationQueueRow` — Advocate + docs + approve/reject
- `DisputeCard` — Dispute summary + resolve
- `AuditLogTable` — Filterable audit log
- `LocationEditor` — State/district/city CRUD
- `KpiCards` — Metrics
- `DataTable` — Generic with export

### Shared
- `FileUpload` — Drag-drop, signed URL upload
- `RatingDisplay` — Stars + count
- `VerificationBadge` — Verified advocate badge
- `PriceDisplay` — INR formatting
- `EmptyState` — Illustration + message
- `ErrorState` — Retry
- `InstallPwaPrompt` — Install banner

## Forms (RHF + Zod)
- `LoginForm`, `SignupForm`, `OtpForm`
- `AdvocateOnboardingForm` (multi-step)
- `PostRequirementForm`
- `BookConsultationForm`
- `MilestoneProposalForm`
- `ReviewForm`
- `DisputeForm`
- `PayoutRequestForm`
