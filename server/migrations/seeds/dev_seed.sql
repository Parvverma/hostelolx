-- seeds/dev_seed.sql
-- Development-only sample data matching the HostelOLX React frontend mock listings.
-- Safe to re-run (uses deterministic UUIDs and ON CONFLICT DO NOTHING).
-- DO NOT run in production.
--
-- Placeholder bcrypt hash below is generated strictly for local dev seeding;
-- replace via bcrypt.hash() in real account registration.

BEGIN;

-- 1. Users (3 verified campus students)
INSERT INTO users (id, email, password_hash, role, is_email_verified, email_verified_at, account_status)
VALUES
  ('11111111-1111-4111-8111-111111111101', 'aarav.sharma@iitd.ac.in', '$2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'student', TRUE, '2024-08-12 09:30:00+05:30', 'active'),
  ('11111111-1111-4111-8111-111111111102', 'priya.nair@iitd.ac.in',   '$2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'student', TRUE, '2023-07-20 11:15:00+05:30', 'active'),
  ('11111111-1111-4111-8111-111111111103', 'rohan.verma@iitd.ac.in',  '$2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'student', TRUE, '2024-09-02 14:45:00+05:30', 'active')
ON CONFLICT (id) DO NOTHING;

-- 2. Student Profiles
INSERT INTO student_profiles (user_id, full_name, college_name, hostel_name, room_number, program, avatar_url, rating_avg, items_sold_count)
VALUES
  ('11111111-1111-4111-8111-111111111101', 'Aarav Sharma', 'IIT Delhi', 'Nilgiri Hostel', '204', 'B.Tech CSE ''27', '/assets/avatar-aarav.jpg', 4.9, 12),
  ('11111111-1111-4111-8111-111111111102', 'Priya Nair',   'IIT Delhi', 'Himadri Hostel', '118', 'B.Tech EE ''26',  '/assets/avatar-priya.jpg', 4.8, 8),
  ('11111111-1111-4111-8111-111111111103', 'Rohan Verma',  'IIT Delhi', 'Satpura Hostel', '312', 'B.Tech ME ''27',  '/assets/avatar-aarav.jpg', 4.9, 5)
ON CONFLICT (user_id) DO NOTHING;

-- 3. Categories
INSERT INTO categories (name, slug, icon_name, display_order)
VALUES
  ('Electronics', 'electronics', 'Laptop',       1),
  ('Books',       'books',       'BookOpen',     2),
  ('Furniture',   'furniture',   'Armchair',     3),
  ('Bicycles',    'bicycles',    'Bike',         4),
  ('Fashion',     'fashion',     'Shirt',        5),
  ('Accessories', 'accessories', 'Watch',        6),
  ('Appliances',  'appliances',  'Refrigerator', 7),
  ('Sports',      'sports',      'Trophy',       8)
ON CONFLICT (slug) DO NOTHING;

-- 4. Listings (Sell, Exchange, and Giveaway examples)
INSERT INTO listings (
  id, seller_id, category_id, title, description, listing_type, condition,
  price, original_price, swap_for, hostel_name, pickup_location, status, is_featured, sold_at
)
VALUES
  (
    '22222222-2222-4222-8222-222222222201',
    '11111111-1111-4111-8111-111111111101',
    (SELECT id FROM categories WHERE slug = 'electronics'),
    'Casio fx-991EX Scientific Calculator',
    'ClassWiz series non-programmable calculator approved for semester exams. Solar + battery backup working smoothly, clean keypad with hard slide cover included.',
    'sell', 'like_new', 650.00, 1395.00, NULL,
    'Satpura Hostel', 'Satpura Hostel Common Room', 'active', TRUE, NULL
  ),
  (
    '22222222-2222-4222-8222-222222222202',
    '11111111-1111-4111-8111-111111111101',
    (SELECT id FROM categories WHERE slug = 'electronics'),
    'Keychron K2 Wireless Mechanical Keyboard (75%)',
    'Used for two semesters during coding labs. Gateron Brown tactile switches—quiet enough for shared hostel rooms. Includes original USB-C braided cable and extra keycaps.',
    'sell', 'good', 3400.00, 7200.00, NULL,
    'Nilgiri Hostel', 'Nilgiri Hostel Lobby', 'active', TRUE, NULL
  ),
  (
    '22222222-2222-4222-8222-222222222203',
    '11111111-1111-4111-8111-111111111101',
    (SELECT id FROM categories WHERE slug = 'furniture'),
    'Oak & Steel Study Table',
    'Sturdy 4x2 ft oak laminate tabletop on a matte black steel frame. Fits beside standard hostel beds and disassembles cleanly with an Allen key.',
    'sell', 'good', 1800.00, 3999.00, NULL,
    'Kailash Hostel', 'Kailash Hostel Gate', 'active', TRUE, NULL
  ),
  (
    '22222222-2222-4222-8222-222222222204',
    '11111111-1111-4111-8111-111111111103',
    (SELECT id FROM categories WHERE slug = 'bicycles'),
    'Firefox Hybrid Campus Bicycle',
    'Smooth 7-speed campus hybrid cycle with freshly serviced brakes and rear rack. Comes with cable lock and detachable front LED light.',
    'sell', 'like_new', 5200.00, 11500.00, NULL,
    'Vindhya Hostel', 'Vindhya Cycle Stand', 'active', TRUE, NULL
  ),
  (
    '22222222-2222-4222-8222-222222222205',
    '11111111-1111-4111-8111-111111111101',
    (SELECT id FROM categories WHERE slug = 'electronics'),
    'Sony WH-CH720N Wireless Headphones',
    'Lightweight active noise-cancelling headphones ideal for library study sessions. Includes charging cable, audio wire, and travel pouch.',
    'sell', 'like_new', 4500.00, 9990.00, NULL,
    'Aravali Hostel', 'Aravali Reception', 'sold', FALSE, '2026-12-20 18:00:00+05:30'
  ),
  (
    '22222222-2222-4222-8222-222222222206',
    '11111111-1111-4111-8111-111111111102',
    (SELECT id FROM categories WHERE slug = 'books'),
    'CS & Algorithms Textbook Bundle',
    'Clean set covering Algorithms (CLRS), Operating Systems, and Computer Networks. Looking to swap for Semester 5 electives or ML/DB reference books.',
    'exchange', 'good', 0.00, NULL, 'Sem 5 electives or ML/DB textbooks',
    'Himadri Hostel', 'Central Library Steps', 'active', FALSE, NULL
  ),
  (
    '22222222-2222-4222-8222-222222222207',
    '11111111-1111-4111-8111-111111111101',
    (SELECT id FROM categories WHERE slug = 'appliances'),
    'Articulated LED Desk Lamp',
    'Warm/cool touch dimmer desk lamp with flexible arm. Works great—passing it on free before moving out of the hostel block.',
    'giveaway', 'fair', 0.00, 950.00, NULL,
    'Shivalik Hostel', 'Shivalik Main Gate', 'sold', FALSE, '2026-12-21 15:20:00+05:30'
  ),
  (
    '22222222-2222-4222-8222-222222222208',
    '11111111-1111-4111-8111-111111111103',
    (SELECT id FROM categories WHERE slug = 'appliances'),
    'Haier 53L Mini Refrigerator',
    'Quiet single-door hostel mini fridge with compact freezer compartment. Purchased 10 months ago, cools fast with zero dents.',
    'sell', 'like_new', 4900.00, 9290.00, NULL,
    'Udaigiri Hostel', 'Udaigiri Hostel Ground Floor', 'active', FALSE, NULL
  ),
  (
    '22222222-2222-4222-8222-222222222209',
    '11111111-1111-4111-8111-111111111102',
    (SELECT id FROM categories WHERE slug = 'furniture'),
    'Ergonomic Mesh Study Chair',
    'Breathable mesh back with lumbar support and smooth height adjustment. Great for long lab report and coding nights.',
    'sell', 'like_new', 2600.00, 5499.00, NULL,
    'Karakorum Hostel', 'Karakorum Lobby', 'active', FALSE, NULL
  )
ON CONFLICT (id) DO NOTHING;

-- 5. Listing Images
INSERT INTO listing_images (id, listing_id, image_url, alt_text, sort_order, is_primary)
VALUES
  ('33333333-3333-4333-8333-333333333301', '22222222-2222-4222-8222-222222222201', '/assets/prod-calculator.jpg',   'Casio fx-991EX calculator front view',        0, TRUE),
  ('33333333-3333-4333-8333-333333333302', '22222222-2222-4222-8222-222222222202', '/assets/prod-keyboard.jpg',     'Keychron K2 mechanical keyboard angle 1',     0, TRUE),
  ('33333333-3333-4333-8333-333333333303', '22222222-2222-4222-8222-222222222202', '/assets/hero-collage.jpg',      'Keychron K2 on hostel study desk',            1, FALSE),
  ('33333333-3333-4333-8333-333333333304', '22222222-2222-4222-8222-222222222203', '/assets/prod-study-table.jpg',  'Oak and steel study table',                   0, TRUE),
  ('33333333-3333-4333-8333-333333333305', '22222222-2222-4222-8222-222222222204', '/assets/prod-bicycle.jpg',      'Firefox hybrid campus bicycle',               0, TRUE),
  ('33333333-3333-4333-8333-333333333306', '22222222-2222-4222-8222-222222222205', '/assets/prod-headphones.jpg',   'Sony WH-CH720N wireless headphones',          0, TRUE),
  ('33333333-3333-4333-8333-333333333307', '22222222-2222-4222-8222-222222222206', '/assets/prod-textbooks.jpg',    'Engineering Sem 4 textbook bundle',           0, TRUE),
  ('33333333-3333-4333-8333-333333333308', '22222222-2222-4222-8222-222222222207', '/assets/prod-desk-lamp.jpg',    'Minimalist articulated LED desk lamp',        0, TRUE),
  ('33333333-3333-4333-8333-333333333309', '22222222-2222-4222-8222-222222222208', '/assets/prod-mini-fridge.jpg',  'Haier 53L mini refrigerator',                 0, TRUE),
  ('33333333-3333-4333-8333-333333333310', '22222222-2222-4222-8222-222222222209', '/assets/prod-office-chair.jpg', 'Ergonomic mesh study chair',                  0, TRUE)
ON CONFLICT (id) DO NOTHING;

-- 6. Wishlists
INSERT INTO wishlists (user_id, listing_id)
VALUES
  ('11111111-1111-4111-8111-111111111101', '22222222-2222-4222-8222-222222222204'),
  ('11111111-1111-4111-8111-111111111101', '22222222-2222-4222-8222-222222222208'),
  ('11111111-1111-4111-8111-111111111102', '22222222-2222-4222-8222-222222222202')
ON CONFLICT (user_id, listing_id) DO NOTHING;

-- 7. Lost & Found Reports
INSERT INTO lost_found_reports (
  id, reporter_id, category_id, report_type, title, description,
  location, hostel_name, incident_date, image_url, status
)
VALUES
  (
    '44444444-4444-4444-8444-444444444401',
    '11111111-1111-4111-8111-111111111102',
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'found',
    'Milton Navy Insulated Bottle',
    'Found on the 2nd floor reading table of the Central Library near the AC vents.',
    'Central Library, 2nd Floor', 'Himadri Hostel', '2026-12-22', '/assets/lost-bottle.jpg', 'open'
  ),
  (
    '44444444-4444-4444-8444-444444444402',
    '11111111-1111-4111-8111-111111111103',
    (SELECT id FROM categories WHERE slug = 'electronics'),
    'lost',
    'Apple AirPods Pro Case (White)',
    'Dropped near the Lecture Hall Complex stairs after the 10 AM algorithms lecture.',
    'LHC Main Staircase', 'Satpura Hostel', '2026-12-21', '/assets/lost-earbuds.jpg', 'open'
  ),
  (
    '44444444-4444-4444-8444-444444444403',
    '11111111-1111-4111-8111-111111111101',
    (SELECT id FROM categories WHERE slug = 'electronics'),
    'found',
    'Casio Scientific Calculator',
    'Left in Exam Hall 302. Has a small blue sticker on the back cover. Deposited at Satpura security desk.',
    'Exam Hall 302 / Satpura Desk', 'Satpura Hostel', '2026-12-20', '/assets/prod-calculator.jpg', 'claimed'
  ),
  (
    '44444444-4444-4444-8444-444444444404',
    '11111111-1111-4111-8111-111111111103',
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'found',
    'Student Campus ID Card',
    'Blue lanyard with a 2nd-year B.Tech ID card found beside the Nilgiri hostel badminton court bench.',
    'Nilgiri Court Bench', 'Nilgiri Hostel', '2026-12-19', NULL, 'open'
  )
ON CONFLICT (id) DO NOTHING;

-- 8. Item Claims
INSERT INTO item_claims (
  id, report_id, claimant_id, proof_message, status, reviewed_by, reviewer_note, reviewed_at
)
VALUES
  (
    '55555555-5555-4555-8555-555555555501',
    '44444444-4444-4444-8444-444444444403',
    '11111111-1111-4111-8111-111111111102',
    'It is mine—there is a small initials mark "PN" scratched lightly inside the sliding cover.',
    'pending', NULL, NULL, NULL
  ),
  (
    '55555555-5555-4555-8555-555555555502',
    '44444444-4444-4444-8444-444444444401',
    '11111111-1111-4111-8111-111111111103',
    'Left a matte navy Milton flask with a dent near the bottom rim during exam prep.',
    'pending', NULL, NULL, NULL
  )
ON CONFLICT (id) DO NOTHING;

-- 9. Conversations
INSERT INTO conversations (id, listing_id, report_id, context_type, last_message_at)
VALUES
  ('66666666-6666-4666-8666-666666666601', '22222222-2222-4222-8222-222222222202', NULL, 'listing', '2026-12-22 10:42:00+05:30'),
  ('66666666-6666-4666-8666-666666666602', '22222222-2222-4222-8222-222222222203', NULL, 'listing', '2026-12-21 19:10:00+05:30')
ON CONFLICT (id) DO NOTHING;

-- 10. Conversation Participants
INSERT INTO conversation_participants (conversation_id, user_id, last_read_at)
VALUES
  ('66666666-6666-4666-8666-666666666601', '11111111-1111-4111-8111-111111111101', '2026-12-22 10:42:00+05:30'),
  ('66666666-6666-4666-8666-666666666601', '11111111-1111-4111-8111-111111111102', '2026-12-22 10:42:00+05:30'),
  ('66666666-6666-4666-8666-666666666602', '11111111-1111-4111-8111-111111111101', '2026-12-21 18:00:00+05:30'),
  ('66666666-6666-4666-8666-666666666602', '11111111-1111-4111-8111-111111111103', '2026-12-21 19:10:00+05:30')
ON CONFLICT (conversation_id, user_id) DO NOTHING;

-- 11. Messages
INSERT INTO messages (id, conversation_id, sender_id, body, message_type, created_at)
VALUES
  ('77777777-7777-4777-8777-777777777701', '66666666-6666-4666-8666-666666666601', '11111111-1111-4111-8111-111111111102', 'Hi Aarav! Is the Keychron K2 still available? Would love to test the Brown switches before buying.', 'text', '2026-12-22 10:36:00+05:30'),
  ('77777777-7777-4777-8777-777777777702', '66666666-6666-4666-8666-666666666601', '11111111-1111-4111-8111-111111111101', 'Hey Priya! Yes, it is available and comes with the original USB-C cable and extra Mac keycaps.', 'text', '2026-12-22 10:39:00+05:30'),
  ('77777777-7777-4777-8777-777777777703', '66666666-6666-4666-8666-666666666601', '11111111-1111-4111-8111-111111111102', 'Awesome! Can we meet near Nilgiri Hostel lobby around 5 PM today?', 'text', '2026-12-22 10:42:00+05:30'),
  ('77777777-7777-4777-8777-777777777704', '66666666-6666-4666-8666-666666666602', '11111111-1111-4111-8111-111111111103', 'Is the Oak & Steel study table still available? I can pick it up this weekend.', 'text', '2026-12-21 19:10:00+05:30')
ON CONFLICT (id) DO NOTHING;

-- 12. Notifications
INSERT INTO notifications (
  id, user_id, actor_id, type, title, body, entity_type, entity_id, action_url, is_read, read_at
)
VALUES
  (
    '88888888-8888-4888-8888-888888888801',
    '11111111-1111-4111-8111-111111111101',
    '11111111-1111-4111-8111-111111111102',
    'new_message',
    'New message from Priya Nair',
    'Awesome! Can we meet near Nilgiri Hostel lobby around 5 PM today?',
    'conversation',
    '66666666-6666-4666-8666-666666666601',
    '/chat?listing=keychron-k2',
    FALSE,
    NULL
  ),
  (
    '88888888-8888-4888-8888-888888888802',
    '11111111-1111-4111-8111-111111111101',
    '11111111-1111-4111-8111-111111111102',
    'claim_submitted',
    'New claim on Casio Scientific Calculator',
    'Priya Nair submitted ownership details for your found report.',
    'item_claim',
    '55555555-5555-4555-8555-555555555501',
    '/lost-and-found',
    FALSE,
    NULL
  ),
  (
    '88888888-8888-4888-8888-888888888803',
    '11111111-1111-4111-8111-111111111101',
    NULL,
    'verification',
    'Student email verified',
    'Your IIT Delhi email has been verified. You can now post and message across all hostels.',
    'user',
    '11111111-1111-4111-8111-111111111101',
    '/profile',
    TRUE,
    '2024-08-12 09:31:00+05:30'
  )
ON CONFLICT (id) DO NOTHING;

COMMIT;
