-- VIKSHANA Supabase PostgreSQL Initial Schema
-- Migrated from Zoho Catalyst Data Store

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. UserMaster (linked to auth.users)
CREATE TABLE IF NOT EXISTS public.user_master (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    role TEXT NOT NULL DEFAULT 'investigator' CHECK (role IN ('admin', 'investigator', 'analyst', 'viewer')),
    department TEXT,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. CaseCategory
CREATE TABLE IF NOT EXISTS public.case_category (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. CaseMaster
CREATE TABLE IF NOT EXISTS public.case_master (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_number TEXT UNIQUE NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    category_id UUID REFERENCES public.case_category(id) ON DELETE SET NULL,
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'under_investigation', 'closed', 'archived')),
    priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    location TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    incident_date TIMESTAMPTZ,
    assigned_officer_id UUID REFERENCES public.user_master(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Victim
CREATE TABLE IF NOT EXISTS public.victim (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    age INTEGER,
    gender TEXT,
    contact TEXT,
    statement TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. ArrestSurrender
CREATE TABLE IF NOT EXISTS public.arrest_surrender (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    person_name TEXT NOT NULL,
    action_type TEXT NOT NULL CHECK (action_type IN ('arrest', 'surrender')),
    action_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    location TEXT,
    charges TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. AuditLog
CREATE TABLE IF NOT EXISTS public.audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.user_master(id) ON DELETE SET NULL,
    user_name TEXT,
    role TEXT,
    action TEXT NOT NULL,
    resource TEXT NOT NULL,
    case_id UUID REFERENCES public.case_master(id) ON DELETE SET NULL,
    status TEXT NOT NULL DEFAULT 'success',
    ip_address TEXT,
    browser TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. AIInteractionLog
CREATE TABLE IF NOT EXISTS public.ai_interaction_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.user_master(id) ON DELETE SET NULL,
    user_name TEXT,
    role TEXT,
    case_id UUID REFERENCES public.case_master(id) ON DELETE SET NULL,
    prompt TEXT NOT NULL,
    response_id TEXT,
    provider TEXT,
    model TEXT,
    confidence TEXT,
    evidence_ids JSONB DEFAULT '[]'::jsonb,
    generated_time TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Conversation
CREATE TABLE IF NOT EXISTS public.conversation (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID REFERENCES public.case_master(id) ON DELETE CASCADE,
    officer_id UUID REFERENCES public.user_master(id) ON DELETE SET NULL,
    title TEXT NOT NULL DEFAULT 'New Investigation',
    is_bookmarked BOOLEAN NOT NULL DEFAULT FALSE,
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    last_message_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Message
CREATE TABLE IF NOT EXISTS public.message (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES public.conversation(id) ON DELETE CASCADE,
    role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
    content TEXT NOT NULL,
    citations JSONB DEFAULT '[]'::jsonb,
    attachment_ids JSONB DEFAULT '[]'::jsonb,
    suggestions JSONB DEFAULT '[]'::jsonb,
    token_usage JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. InvestigationMemory
CREATE TABLE IF NOT EXISTS public.investigation_memory (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    officer_id UUID REFERENCES public.user_master(id) ON DELETE SET NULL,
    fact_type TEXT NOT NULL CHECK (fact_type IN ('correction', 'pinned_finding', 'ignored_entity', 'preference')),
    content TEXT NOT NULL,
    ref_type TEXT,
    ref_id TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Attachment
CREATE TABLE IF NOT EXISTS public.attachment (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID REFERENCES public.case_master(id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES public.conversation(id) ON DELETE SET NULL,
    filename TEXT NOT NULL,
    mime_type TEXT NOT NULL,
    size_bytes BIGINT NOT NULL DEFAULT 0,
    extracted_text TEXT,
    storage_path TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'ready' CHECK (status IN ('processing', 'ready', 'failed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. Witness
CREATE TABLE IF NOT EXISTS public.witness (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    contact TEXT,
    statement_summary TEXT,
    statement_full TEXT,
    reliability_score NUMERIC(4,2) DEFAULT 0.5,
    is_ignored BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. Suspect
CREATE TABLE IF NOT EXISTS public.suspect (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    alias TEXT,
    description TEXT,
    risk_level TEXT NOT NULL DEFAULT 'medium' CHECK (risk_level IN ('low', 'medium', 'high')),
    status TEXT NOT NULL DEFAULT 'person_of_interest' CHECK (status IN ('person_of_interest', 'charged', 'cleared')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. CCTVFootage
CREATE TABLE IF NOT EXISTS public.cctv_footage (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    location TEXT NOT NULL,
    captured_at TIMESTAMPTZ NOT NULL,
    description TEXT,
    confidence_score NUMERIC(4,2) DEFAULT 0.0,
    storage_path TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. PhoneRecord
CREATE TABLE IF NOT EXISTS public.phone_record (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    caller TEXT NOT NULL,
    receiver TEXT NOT NULL,
    call_time TIMESTAMPTZ NOT NULL,
    duration_seconds INTEGER NOT NULL DEFAULT 0,
    call_type TEXT,
    is_suspicious BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 16. FinancialTransaction
CREATE TABLE IF NOT EXISTS public.financial_transaction (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES public.case_master(id) ON DELETE CASCADE,
    from_account TEXT NOT NULL,
    to_account TEXT NOT NULL,
    amount NUMERIC(15,2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'INR',
    transaction_time TIMESTAMPTZ NOT NULL,
    is_flagged BOOLEAN NOT NULL DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_case_master_status ON public.case_master(status);
CREATE INDEX IF NOT EXISTS idx_conversation_case_id ON public.conversation(case_id);
CREATE INDEX IF NOT EXISTS idx_message_conversation_id ON public.message(conversation_id);
CREATE INDEX IF NOT EXISTS idx_witness_case_id ON public.witness(case_id);
CREATE INDEX IF NOT EXISTS idx_suspect_case_id ON public.suspect(case_id);
CREATE INDEX IF NOT EXISTS idx_audit_log_created_at ON public.audit_log(created_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE public.user_master ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.case_category ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.case_master ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.victim ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arrest_surrender ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_interaction_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversation ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.investigation_memory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attachment ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.witness ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suspect ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cctv_footage ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.phone_record ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.financial_transaction ENABLE ROW LEVEL SECURITY;

-- Basic RLS Policies for Authenticated Users
CREATE POLICY "Authenticated users can read cases" ON public.case_master FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert cases" ON public.case_master FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update cases" ON public.case_master FOR UPDATE TO authenticated USING (true);

CREATE POLICY "Users can read own profile" ON public.user_master FOR SELECT TO authenticated USING (auth.uid() = auth_user_id);
CREATE POLICY "Authenticated users can read conversations" ON public.conversation FOR ALL TO authenticated USING (true);
CREATE POLICY "Authenticated users can access messages" ON public.message FOR ALL TO authenticated USING (true);
CREATE POLICY "Authenticated users can access attachments" ON public.attachment FOR ALL TO authenticated USING (true);
