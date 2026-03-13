-- Allow anonymous read for public pages (landing, search, advocate profile)
CREATE POLICY advocate_profiles_anon_approved ON advocate_profiles FOR SELECT TO anon
  USING (verification_status = 'approved' AND deleted_at IS NULL);

CREATE POLICY states_anon ON states FOR SELECT TO anon USING (true);
CREATE POLICY districts_anon ON districts FOR SELECT TO anon USING (true);
CREATE POLICY cities_anon ON cities FOR SELECT TO anon USING (true);
CREATE POLICY police_stations_anon ON police_stations FOR SELECT TO anon USING (true);
CREATE POLICY courts_anon ON courts FOR SELECT TO anon USING (true);
CREATE POLICY legal_issues_anon ON legal_issues FOR SELECT TO anon USING (true);
CREATE POLICY practice_areas_anon ON practice_areas FOR SELECT TO anon USING (true);
CREATE POLICY languages_anon ON languages FOR SELECT TO anon USING (true);
CREATE POLICY advocate_coverage_areas_anon ON advocate_coverage_areas FOR SELECT TO anon USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_coverage_areas.advocate_profile_id AND ap.verification_status = 'approved' AND ap.deleted_at IS NULL)
);
CREATE POLICY advocate_practice_areas_anon ON advocate_practice_areas FOR SELECT TO anon USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_practice_areas.advocate_profile_id AND ap.verification_status = 'approved' AND ap.deleted_at IS NULL)
);
CREATE POLICY advocate_languages_anon ON advocate_languages FOR SELECT TO anon USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = advocate_languages.advocate_profile_id AND ap.verification_status = 'approved' AND ap.deleted_at IS NULL)
);
CREATE POLICY reviews_anon ON reviews FOR SELECT TO anon USING (
  EXISTS (SELECT 1 FROM advocate_profiles ap WHERE ap.id = reviews.advocate_profile_id AND ap.verification_status = 'approved')
);
CREATE POLICY cms_pages_anon ON cms_pages FOR SELECT TO anon USING (published = true);
CREATE POLICY faqs_anon ON faqs FOR SELECT TO anon USING (true);
