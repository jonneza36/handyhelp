-- Unified HandyHelp DB schema for bookings, providers, services, profiles, messages, and reviews
-- Run this file in the Supabase SQL editor or via psql connected to your Supabase database.

-- Ensure pgcrypto is available for gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Profiles table: separate user profile data from auth.users
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  first_name text,
  last_name text,
  full_name text,
  email text,
  phone text,
  avatar_url text,
  role text DEFAULT 'customer',
  id_number text,
  assigned_services text,
  updated_at timestamptz DEFAULT now(),
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Migration: Ensure created_at exists in profiles
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS created_at timestamptz DEFAULT now();

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Public profiles are viewable by everyone"
  ON public.profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

GRANT ALL ON TABLE public.profiles TO authenticated;
GRANT ALL ON TABLE public.profiles TO service_role;

-- Functions and Triggers for automatic profile creation
-- Function to handle new user creation in auth.users table
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, first_name, last_name, avatar_url, role)
  VALUES (
    NEW.id, 
    NEW.email, 
    NEW.raw_user_meta_data->>'full_name', 
    NEW.raw_user_meta_data->>'first_name', 
    NEW.raw_user_meta_data->>'last_name', 
    NEW.raw_user_meta_data->>'avatar_url',
    CASE WHEN LOWER(NEW.email) = 'handyhelpadmin@gmail.com' THEN 'admin' ELSE 'customer' END
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to call handle_new_user function after a new user is inserted into auth.users
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Providers table: admin-managed workers linked to auth.users
CREATE TABLE IF NOT EXISTS public.providers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  first_name text,
  middle_name text,
  last_name text,
  full_name text NOT NULL,
  email text NOT NULL,
  phone text,
  avatar_url text,
  role text DEFAULT 'provider',
  staff_id text,
  assigned_services text,
  team text,
  expertise text,
  location_unit text,
  work_schedule text,
  availability_status text DEFAULT 'Off Duty',
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Migration: Ensure all columns exist in providers if the table was created in an older version
-- Remove the old constraint that forced the 'id' to be a valid Auth User ID
ALTER TABLE IF EXISTS public.providers DROP CONSTRAINT IF EXISTS providers_id_fkey;

ALTER TABLE public.providers ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS first_name text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS middle_name text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS last_name text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS full_name text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS email text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS phone text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS staff_id text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS team text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS expertise text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS location_unit text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS work_schedule text;
ALTER TABLE public.providers ADD COLUMN IF NOT EXISTS availability_status text DEFAULT 'Off Duty';

ALTER TABLE public.providers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public providers are viewable by everyone" ON public.providers;
CREATE POLICY "Public providers are viewable by everyone"
  ON public.providers FOR SELECT USING (true);

DROP POLICY IF EXISTS "Providers can update their own profile" ON public.providers;
CREATE POLICY "Providers can update their own profile"
  ON public.providers FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "Admins can manage provider profiles" ON public.providers;
CREATE POLICY "Admins can manage provider profiles"
  ON public.providers FOR ALL
  TO authenticated, service_role
  USING (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com')
  WITH CHECK (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com');

GRANT ALL ON TABLE public.providers TO authenticated;
GRANT ALL ON TABLE public.providers TO service_role;

-- Services table: catalog entries that can be assigned to providers.
CREATE TABLE IF NOT EXISTS public.services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  price numeric NOT NULL,
  category text,
  team text,
  provider_id uuid REFERENCES public.providers(id) ON DELETE SET NULL,
  image_url text,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Migration: Ensure the team column exists if the table was created in an older version
ALTER TABLE public.services ADD COLUMN IF NOT EXISTS team text;

ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public services are viewable by everyone" ON public.services;
CREATE POLICY "Public services are viewable by everyone"
  ON public.services FOR SELECT USING (true);

DROP POLICY IF EXISTS "Admins can manage services" ON public.services;
CREATE POLICY "Admins can manage services"
  ON public.services FOR ALL
  TO authenticated, service_role
  USING (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com')
  WITH CHECK (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com');

DROP POLICY IF EXISTS "Providers can view their own services" ON public.services;
CREATE POLICY "Providers can view their own services"
  ON public.services FOR SELECT
  USING (provider_id = auth.uid());

GRANT ALL ON TABLE public.services TO authenticated;
GRANT ALL ON TABLE public.services TO service_role;

-- Bookings table for HandyHelp
CREATE TABLE IF NOT EXISTS public.bookings (
  id bigint PRIMARY KEY GENERATED BY DEFAULT AS IDENTITY,
  customer_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  service_id uuid REFERENCES public.services(id) ON DELETE SET NULL,
  service_name text,
  booking_date timestamptz,
  status text,
  notes text,
  payment_method text,
  created_at timestamptz DEFAULT now(),
  confirmation_status text DEFAULT 'pending',
  confirmed_by uuid REFERENCES auth.users(id),
  confirmed_at timestamptz,
  decline_reason text,
  admin_notes text,
  provider_id uuid REFERENCES public.providers(id),
  price numeric
);

-- Migration: Ensure the price column exists if the table was created in an older version
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS price numeric;

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow select own bookings" ON public.bookings;
CREATE POLICY "Allow select own bookings" ON public.bookings
  FOR SELECT
  USING (auth.uid() = customer_id);

DROP POLICY IF EXISTS "Allow insert own bookings" ON public.bookings;
CREATE POLICY "Allow insert own bookings" ON public.bookings
  FOR INSERT
  WITH CHECK (auth.uid() = customer_id);

DROP POLICY IF EXISTS "Allow update own bookings" ON public.bookings;
CREATE POLICY "Allow update own bookings" ON public.bookings
  FOR UPDATE
  USING (auth.uid() = customer_id)
  WITH CHECK (auth.uid() = customer_id);

DROP POLICY IF EXISTS "Allow delete own bookings" ON public.bookings;
CREATE POLICY "Allow delete own bookings" ON public.bookings
  FOR DELETE
  USING (auth.uid() = customer_id);

DROP POLICY IF EXISTS "Allow admin full access" ON public.bookings;
CREATE POLICY "Allow admin full access" ON public.bookings
  FOR ALL
  TO authenticated, service_role
  USING (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com')
  WITH CHECK (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com');

GRANT ALL ON TABLE public.bookings TO authenticated;
GRANT ALL ON TABLE public.bookings TO service_role;

CREATE INDEX IF NOT EXISTS idx_bookings_customer_date ON public.bookings (customer_id, booking_date DESC);

-- Messages table for booking communications
CREATE TABLE IF NOT EXISTS public.messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id bigint REFERENCES public.bookings(id) ON DELETE CASCADE,
  sender_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  recipient_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  message text NOT NULL,
  sender_role text DEFAULT 'customer',
  is_read boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow users to select own messages" ON public.messages;
CREATE POLICY "Allow users to select own messages" ON public.messages
  FOR SELECT
  USING (auth.uid() = sender_id OR auth.uid() = recipient_id);

DROP POLICY IF EXISTS "Allow users to insert own messages" ON public.messages;
CREATE POLICY "Allow users to insert own messages" ON public.messages
  FOR INSERT
  WITH CHECK (auth.uid() = sender_id);

DROP POLICY IF EXISTS "Allow admin full access to messages" ON public.messages;
CREATE POLICY "Allow admin full access to messages" ON public.messages
  FOR ALL
  TO authenticated, service_role
  USING (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com')
  WITH CHECK (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com');

GRANT ALL ON TABLE public.messages TO authenticated;
GRANT ALL ON TABLE public.messages TO service_role;

-- Reviews table for customer feedback
CREATE TABLE IF NOT EXISTS public.reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id bigint REFERENCES public.bookings(id) ON DELETE CASCADE,
  customer_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  rating integer NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment text,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public select reviews" ON public.reviews;
CREATE POLICY "Allow public select reviews" ON public.reviews
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow users to insert own reviews" ON public.reviews;
CREATE POLICY "Allow users to insert own reviews" ON public.reviews
  FOR INSERT
  WITH CHECK (auth.uid() = customer_id);

DROP POLICY IF EXISTS "Allow admin full access to reviews" ON public.reviews;
CREATE POLICY "Allow admin full access to reviews" ON public.reviews
  FOR ALL
  TO authenticated, service_role
  USING (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com')
  WITH CHECK (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com');

GRANT ALL ON TABLE public.reviews TO authenticated;
GRANT ALL ON TABLE public.reviews TO service_role;

-- Notifications table for system alerts
CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id bigint REFERENCES public.bookings(id) ON DELETE CASCADE,
  customer_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  notification_type text NOT NULL,
  message text NOT NULL,
  is_read boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own notifications" ON public.notifications;
CREATE POLICY "Users can view their own notifications"
  ON public.notifications FOR SELECT
  USING (auth.uid() = customer_id);

DROP POLICY IF EXISTS "Admins can insert notifications" ON public.notifications;
CREATE POLICY "Admins can insert notifications"
  ON public.notifications FOR INSERT
  TO authenticated
  WITH CHECK (auth.jwt() ->> 'email' = 'handyhelpadmin@gmail.com');

GRANT ALL ON TABLE public.notifications TO authenticated;
GRANT ALL ON TABLE public.notifications TO service_role;

-- Seed data for 10 Pro Services
INSERT INTO public.services (name, description, price, category, team, image_url) VALUES
('Elite Deep Home Cleaning', 'Hospital-grade sanitization, steam cleaning for carpets, and detailed scrubbing for all rooms including hard-to-reach areas.', 2850, 'Cleaning', 'Elite Cleaners', 'https://images.unsplash.com/photo-1581578731548-c64695ce6958'),
('Kitchen Sink Repair', 'Fixing leaks, clogs, and faucet replacements.', 850, 'Plumbing', 'Pipe Masters', 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a'),
('Full House Repainting', 'Quality interior and exterior painting services.', 15000, 'Painting', 'Color Pros', 'https://images.unsplash.com/photo-1589939705384-5185138a04b9'),
('AC General Cleaning', 'Standard split-type or window AC maintenance.', 1200, 'Electrical', 'Cool Breeze', 'https://images.unsplash.com/photo-1563453392212-326f5e854473'),
('Garden Maintenance', 'Grass cutting, weeding, and plant grooming.', 1800, 'Handyman', 'Green Thumbs', 'https://images.unsplash.com/photo-1558905734-b830c05a02c5'),
('Door Lock Installation', 'Smart lock or traditional deadbolt installation.', 1100, 'Handyman', 'Secure Home', 'https://images.unsplash.com/photo-1507034589631-9457596c992a'),
('Electrical Rewiring', 'Safety inspection and wiring repairs.', 3500, 'Electrical', 'Volt Surge', 'https://images.unsplash.com/photo-1555664424-778a1e5e1b48'),
('Sofa Steam Cleaning', 'Remove stains and allergens from your upholstery.', 2200, 'Cleaning', 'Elite Cleaners', 'https://images.unsplash.com/photo-1540518614846-7eded433c457'),
('Roof Leak Repair', 'Identifying and patching roof leaks safely.', 4500, 'Handyman', 'Roof Guard', 'https://images.unsplash.com/photo-1632759145351-1d592919f522'),
('CCTV Setup', 'Installation of 4-camera home security system.', 8000, 'Electrical', 'Tech Shield', 'https://images.unsplash.com/photo-1557597774-9d2739f85a76'),
('Professional Pest Control', 'Comprehensive treatment for termites, cockroaches, and rodents with 6-month warranty.', 3200, 'Cleaning', 'Bug Busters', null),
('Smart Home Hub Setup', 'Integration of smart lights, locks, and speakers into a unified voice-controlled system.', 2500, 'Electrical', 'Tech Shield', null),
('Toilet & Bidet Installation', 'Complete bathroom fixture setup and water line testing.', 1400, 'Plumbing', 'Pipe Masters', null),
('Furniture Assembly', 'Flat-pack furniture assembly (IKEA/Home Depot) by experienced handymen.', 1200, 'Handyman', 'Quick Fix', null),
('Disinfection Service', 'UV-C and chemical misting for anti-viral protection in homes and offices.', 1950, 'Cleaning', 'Elite Cleaners', null);

-- Seed data for Service Providers
INSERT INTO public.providers (first_name, last_name, full_name, email, phone, staff_id, team, expertise, location_unit, work_schedule, availability_status) VALUES
('John', 'Doe', 'John Doe', 'john.doe@handyhelp.com', '+639123456789', 'STF-001', 'Pipe Masters', 'Plumbing, Leak Repair, Installation', 'Unit A, North Sector', 'Mon-Fri 8AM-5PM', 'Active (On Duty)'),
('Jane', 'Smith', 'Jane Smith', 'jane.smith@handyhelp.com', '+639234567890', 'STF-002', 'Elite Cleaners', 'Deep Cleaning, Sanitization, Upholstery', 'Unit B, West Sector', 'Mon-Sat 9AM-6PM', 'Active (On Duty)'),
('Michael', 'Ross', 'Michael Ross', 'm.ross@handyhelp.com', '+639345678901', 'STF-003', 'Volt Surge', 'Electrical Wiring, CCTV, AC Cleaning', 'Unit C, South Sector', 'Tue-Sun 10AM-7PM', 'On Assignment'),
('Sarah', 'Connor', 'Sarah Connor', 's.connor@handyhelp.com', '+639456789012', 'STF-004', 'Secure Home', 'Locksmith, Furniture Assembly, Roofing', 'Unit D, East Sector', 'Mon-Fri 7AM-4PM', 'Off Duty');

-- This forces the API to refresh its knowledge of the table structure
NOTIFY pgrst, 'reload schema';
