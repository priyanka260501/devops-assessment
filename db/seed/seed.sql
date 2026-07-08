-- =========================================
-- Seed data: hotel_bookings + booking_events
-- Generates 150 bookings across multiple cities, orgs, and statuses,
-- plus events for roughly half of them.
-- =========================================

-- Fixed arrays for orgs/cities/statuses. NOTE: we index into these arrays
-- with a per-row random offset rather than using an uncorrelated scalar
-- subquery like "(SELECT ... ORDER BY random() LIMIT 1)" - Postgres treats
-- uncorrelated subqueries as InitPlans and evaluates them ONCE for the
-- whole query regardless of random(), which silently produces identical
-- values on every row. Array indexing avoids that trap.
WITH generated AS (
    SELECT
        gen_random_uuid() AS id,
        (ARRAY[
            '11111111-1111-1111-1111-111111111111',
            '22222222-2222-2222-2222-222222222222',
            '33333333-3333-3333-3333-333333333333',
            '44444444-4444-4444-4444-444444444444'
        ]::uuid[])[floor(random() * 4)::int + 1] AS org_id,
        'hotel_' || (floor(random() * 30) + 1)::int AS hotel_id,
        (ARRAY['delhi', 'mumbai', 'pune', 'bangalore', 'hyderabad'])[floor(random() * 5)::int + 1] AS city,
        (CURRENT_DATE - (floor(random() * 60))::int) AS checkin_date,
        (CURRENT_DATE - (floor(random() * 60))::int + (floor(random() * 5) + 1)::int) AS checkout_date,
        round((random() * 45000 + 2000)::numeric, 2) AS amount,
        (ARRAY['confirmed', 'cancelled', 'completed', 'pending'])[floor(random() * 4)::int + 1] AS status,
        -- Spread created_at across the last 90 days so some rows fall
        -- inside and some outside the 30-day window used by the target query
        (now() - (floor(random() * 90) || ' days')::interval) AS created_at
    FROM generate_series(1, 150)
)
INSERT INTO hotel_bookings (id, org_id, hotel_id, city, checkin_date, checkout_date, amount, status, created_at)
SELECT id, org_id, hotel_id, city, checkin_date, checkout_date, amount, status, created_at
FROM generated;

-- Booking events for roughly half of the bookings (1-3 events each)
INSERT INTO booking_events (booking_id, event_type, payload, created_at)
SELECT
    b.id,
    (ARRAY['created', 'payment_received', 'confirmed', 'cancelled', 'checked_in', 'checked_out'])[floor(random() * 6)::int + 1],
    jsonb_build_object('note', 'auto-generated seed event', 'source', 'seed_script'),
    b.created_at + (floor(random() * 24) || ' hours')::interval
FROM hotel_bookings b
CROSS JOIN generate_series(1, (floor(random() * 3) + 1)::int)
WHERE random() < 0.5;
