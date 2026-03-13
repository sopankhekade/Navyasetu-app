-- Practice areas
INSERT INTO practice_areas (slug, name_en, name_hi) VALUES
  ('cybercrime-bank-freeze', 'Cybercrime & Bank Freeze', 'साइबर अपराध और बैंक फ्रीज'),
  ('criminal-law', 'Criminal Law', 'आपराधिक कानून'),
  ('consumer-law', 'Consumer Law', 'उपभोक्ता कानून'),
  ('civil-litigation', 'Civil Litigation', 'सिविल मुकदमेबाजी'),
  ('family-law', 'Family Law', 'पारिवारिक कानून'),
  ('property-law', 'Property Law', 'संपत्ति कानून'),
  ('documentation', 'Documentation', 'दस्तावेज़ीकरण')
ON CONFLICT (slug) DO NOTHING;
