-- Milestone templates for Bank Account Freeze (link to legal_issue by slug)
INSERT INTO milestone_templates (legal_issue_id, name, description, sort_order, suggested_amount_min, suggested_amount_max)
SELECT li.id, t.name, t.description, t.sort_order, t.suggested_amount_min, t.suggested_amount_max
FROM legal_issues li
CROSS JOIN (VALUES
  ('Initial consultation', 'Understand case, documents, and strategy', 1, 50000, 150000),
  ('Document review', 'Review FIR, notices, bank letters', 2, 100000, 250000),
  ('Representation to bank', 'Draft and submit representation to bank', 3, 150000, 400000),
  ('Police / Cyber cell follow-up', 'Liaison with police/cyber cell', 4, 200000, 500000),
  ('Court filing if needed', 'File petition if required', 5, 500000, 1500000),
  ('Closure support', 'Documentation and closure', 6, 50000, 150000)
) AS t(name, description, sort_order, suggested_amount_min, suggested_amount_max)
WHERE li.slug = 'bank-account-freeze';
