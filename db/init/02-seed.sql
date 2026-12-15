-- Two sample attendees so the list is not empty on first start.
INSERT INTO registrations (full_name, email, phone, company, session_track, served_by)
VALUES
    ('Thandi Mokoena', 'thandi@example.com', '+27 82 555 0101', 'Acme Logistics', 'Volumes deep dive', 'seed-script'),
    ('Pieter van Wyk', 'pieter@example.com', NULL, 'Karoo Cloud', 'Compose in practice', 'seed-script')
ON CONFLICT (email) DO NOTHING;
