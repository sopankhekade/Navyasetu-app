-- Legal issues (sample; expand for PAN-India)
INSERT INTO legal_issues (id, slug, name_en, name_hi, description, sort_order) VALUES
  (uuid_generate_v4(), 'bank-account-freeze', 'Bank Account Freeze', 'बैंक खाता फ्रीज', 'Cybercrime-related bank account freezes, unfreezing assistance', 1),
  (uuid_generate_v4(), 'cybercrime', 'Cyber Crime', 'साइबर अपराध', 'Cyber fraud, phishing, online scams, IT Act matters', 2),
  (uuid_generate_v4(), 'police-notice', 'Police / Cyber Cell Notice', 'पुलिस / साइबर सेल नोटिस', 'Response to police notices, cyber cell summons', 3),
  (uuid_generate_v4(), 'consumer-dispute', 'Consumer Dispute', 'उपभोक्ता विवाद', 'Consumer court, defective goods, services', 4),
  (uuid_generate_v4(), 'property-dispute', 'Property Dispute', 'संपत्ति विवाद', 'Property documentation, title, possession', 5),
  (uuid_generate_v4(), 'family-law', 'Family Law', 'पारिवारिक कानून', 'Divorce, maintenance, custody, succession', 6),
  (uuid_generate_v4(), 'criminal-defense', 'Criminal Defense', 'आपराधिक बचाव', 'Bail, FIR, criminal trial representation', 7),
  (uuid_generate_v4(), 'documentation', 'Legal Documentation', 'कानूनी दस्तावेज़', 'Affidavits, agreements, notarisation', 8)
ON CONFLICT (slug) DO NOTHING;
