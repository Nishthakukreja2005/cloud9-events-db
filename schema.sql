-- =====================================================================
-- CLOUD9 EVENTS - DATABASE SCHEMA
-- =====================================================================

CREATE TYPE user_role AS ENUM ('client', 'planner', 'admin');
CREATE TYPE planning_tier AS ENUM ('PREMIUM_STANDARD', 'LUXURY_ELITE');
CREATE TYPE duration_type AS ENUM ('1_DAY', '2_DAYS', 'MULTI_DAY');
CREATE TYPE milestone_status AS ENUM ('PENDING', 'IN_PROGRESS', 'COMPLETED');
CREATE TYPE matrix_criticality AS ENUM ('OPTIMAL', 'STABLE', 'CRITICAL');
CREATE TYPE suggestion_category AS ENUM ('Theme & Staging', 'Gastronomy & Feast', 'Entertainment & Flow', 'Logistics & Risk', 'Timeline & Pacing');

-- Users Profiles Table
CREATE TABLE public.users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    role user_role DEFAULT 'client'::user_role,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Core Events Management Table
CREATE TABLE public.events (
    event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID REFERENCES public.users(user_id) ON DELETE RESTRICT NOT NULL,
    event_title TEXT NOT NULL,
    event_type TEXT NOT NULL,
    planning_tier planning_tier DEFAULT 'PREMIUM_STANDARD'::planning_tier,
    target_date DATE NOT NULL,
    duration duration_type DEFAULT '1_DAY'::duration_type,
    time_of_day TEXT,
    venue_name TEXT,
    expected_guest_pax INT NOT NULL CHECK (expected_guest_pax > 0),
    total_budget NUMERIC(15, 2) NOT NULL,
    budget_flexibility_threshold INT DEFAULT 10,
    calculated_scale_index TEXT,
    special_addons TEXT[],
    timeline_health INT DEFAULT 100 CHECK (timeline_health BETWEEN 0 AND 100),
    status TEXT DEFAULT 'Drafting',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Vendors Inventory Table
CREATE TABLE public.vendors (
    vendor_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    location TEXT,
    rating_summary TEXT DEFAULT '5.0 (100+ Reviews)',
    cover_image TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Junction Table: Vendor Selected Matches
CREATE TABLE public.event_vendor_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID REFERENCES public.events(event_id) ON DELETE CASCADE NOT NULL,
    vendor_id UUID REFERENCES public.vendors(vendor_id) ON DELETE RESTRICT NOT NULL,
    ai_match_score INT CHECK (ai_match_score BETWEEN 0 AND 100),
    is_selected BOOLEAN DEFAULT TRUE
);

-- Real-time AI Agent Orchestration Diagnostics Tracker
CREATE TABLE public.ai_orchestrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID REFERENCES public.events(event_id) ON DELETE CASCADE NOT NULL,
    agent_name TEXT NOT NULL,
    agent_status TEXT NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    last_run TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Dynamic Matrix Recommendations Hub
CREATE TABLE public.ai_suggestions_hub (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID REFERENCES public.events(event_id) ON DELETE CASCADE NOT NULL,
    category suggestion_category NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    is_applied BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Optimization Speed Indexes
CREATE INDEX IF NOT EXISTS idx_events_status_tracker ON public.events(status);
CREATE INDEX IF NOT EXISTS idx_suggestions_composite_search ON public.ai_suggestions_hub(event_id, category);