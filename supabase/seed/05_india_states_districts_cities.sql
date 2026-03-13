-- Sample India states (expand with full PAN-India import)
INSERT INTO states (id, name, code)
SELECT uuid_generate_v4(), name, code FROM (VALUES
  ('Maharashtra', 'MH'),
  ('Delhi', 'DL'),
  ('Karnataka', 'KA'),
  ('Tamil Nadu', 'TN'),
  ('Uttar Pradesh', 'UP')
) AS t(name, code)
WHERE NOT EXISTS (SELECT 1 FROM states s WHERE s.code = t.code);

-- Districts for Maharashtra
INSERT INTO districts (state_id, name)
SELECT s.id, d.name FROM states s
CROSS JOIN (VALUES ('Mumbai'), ('Pune'), ('Thane')) AS d(name)
WHERE s.code = 'MH'
AND NOT EXISTS (SELECT 1 FROM districts d2 WHERE d2.state_id = s.id AND d2.name = d.name);

-- Districts for Delhi, Karnataka, TN, UP
INSERT INTO districts (state_id, name)
SELECT s.id, d.name FROM states s
CROSS JOIN (VALUES ('Central Delhi'), ('South Delhi')) AS d(name) WHERE s.code = 'DL'
UNION ALL
SELECT s.id, 'Bangalore Urban' FROM states s WHERE s.code = 'KA'
UNION ALL
SELECT s.id, 'Chennai' FROM states s WHERE s.code = 'TN'
UNION ALL
SELECT s.id, 'Lucknow' FROM states s WHERE s.code = 'UP';

-- Cities (sample)
INSERT INTO cities (district_id, name)
SELECT d.id, c.name
FROM districts d
JOIN states s ON s.id = d.state_id
CROSS JOIN LATERAL (VALUES 
  ('Mumbai', 'Mumbai'), ('Mumbai', 'Navi Mumbai'), ('Pune', 'Pune'), ('Thane', 'Thane')
) AS c(district_name, name)
WHERE d.name = c.district_name AND s.code = 'MH'
AND NOT EXISTS (SELECT 1 FROM cities c2 WHERE c2.district_id = d.id AND c2.name = c.name);
