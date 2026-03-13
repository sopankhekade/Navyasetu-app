-- Languages (India + English)
INSERT INTO languages (code, name_en, name_native) VALUES
  ('en', 'English', 'English'),
  ('hi', 'Hindi', 'हिन्दी'),
  ('mr', 'Marathi', 'मराठी'),
  ('ta', 'Tamil', 'தமிழ்'),
  ('te', 'Telugu', 'తెలుగు'),
  ('bn', 'Bengali', 'বাংলা'),
  ('gu', 'Gujarati', 'ગુજરાતી'),
  ('kn', 'Kannada', 'ಕನ್ನಡ'),
  ('ml', 'Malayalam', 'മലയാളം'),
  ('pa', 'Punjabi', 'ਪੰਜਾਬੀ')
ON CONFLICT (code) DO NOTHING;
