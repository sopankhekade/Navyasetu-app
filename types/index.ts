// App role (mirrors DB enum)
export type AppRole =
  | "public"
  | "user"
  | "advocate"
  | "advocate_junior"
  | "admin"
  | "super_admin"
  | "verification"
  | "support";

export type VerificationStatus =
  | "pending"
  | "in_review"
  | "approved"
  | "rejected"
  | "suspended";

export type OrderStatus =
  | "draft"
  | "pending_payment"
  | "paid"
  | "in_progress"
  | "completed"
  | "cancelled"
  | "refunded"
  | "disputed";

export type CaseStatus =
  | "lead"
  | "intake"
  | "proposal_sent"
  | "hired"
  | "in_progress"
  | "completed"
  | "cancelled"
  | "disputed";

export interface Profile {
  id: string;
  role: AppRole;
  display_name: string | null;
  full_name: string | null;
  email: string | null;
  phone: string | null;
  avatar_url: string | null;
  locale: string;
  kyc_status: string;
  created_at: string;
  updated_at: string;
}

export interface AdvocateProfile {
  id: string;
  user_id: string;
  bar_council_state_id: string | null;
  enrollment_number: string | null;
  years_of_practice: number | null;
  consultation_fee_min: number | null;
  consultation_fee_max: number | null;
  bio: string | null;
  is_online_available: boolean;
  verification_status: VerificationStatus;
  verified_at: string | null;
  created_at: string;
  updated_at: string;
  profiles?: Profile | null;
}

export interface State {
  id: string;
  name: string;
  code: string | null;
}

export interface District {
  id: string;
  state_id: string;
  name: string;
}

export interface City {
  id: string;
  district_id: string;
  name: string;
}

export interface LegalIssue {
  id: string;
  slug: string;
  name_en: string;
  name_hi: string | null;
  description: string | null;
  sort_order: number;
}

export interface PracticeArea {
  id: string;
  slug: string;
  name_en: string;
  name_hi: string | null;
}
