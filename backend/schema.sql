-- Enterprise ATS Database Schema
-- Multi-tenant PostgreSQL with schema-based isolation

-- ============================================================================
-- PUBLIC SCHEMA (Platform-level)
-- ============================================================================

-- Plans/Pricing Tiers
CREATE TABLE plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    price_monthly DECIMAL(10,2) NOT NULL,
    price_yearly DECIMAL(10,2),
    job_limit INTEGER DEFAULT 5,
    candidate_limit INTEGER DEFAULT 500,
    user_limit INTEGER DEFAULT 3,
    features JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tenants (Organizations)
CREATE TABLE tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    subdomain VARCHAR(50) UNIQUE,
    plan_id UUID REFERENCES plans(id),
    status VARCHAR(20) DEFAULT 'active',
    
    -- Organization Details
    industry VARCHAR(100),
    company_size VARCHAR(50),
    website VARCHAR(255),
    logo_url TEXT,
    
    -- Settings
    settings JSONB DEFAULT '{}',
    custom_branding JSONB DEFAULT '{}',
    
    -- Billing
    billing_email VARCHAR(255),
    stripe_customer_id VARCHAR(100),
    subscription_status VARCHAR(20) DEFAULT 'trial',
    trial_ends_at TIMESTAMPTZ,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Platform-level Roles
CREATE TABLE platform_roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(50) NOT NULL,
    description TEXT,
    permissions JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Platform Users (Super Admins)
CREATE TABLE platform_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    role_id UUID REFERENCES platform_roles(id),
    status VARCHAR(20) DEFAULT 'active',
    mfa_enabled BOOLEAN DEFAULT FALSE,
    mfa_secret VARCHAR(255),
    last_login TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- TENANT SCHEMA (Organization-level)
-- ============================================================================

-- Tenant-level Roles
CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    is_system_role BOOLEAN DEFAULT FALSE,
    permissions JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tenant Users
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255),
    
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    avatar_url TEXT,
    phone VARCHAR(50),
    
    role_id UUID REFERENCES roles(id),
    department_id UUID,
    manager_id UUID REFERENCES users(id),
    employment_type VARCHAR(20) DEFAULT 'full-time',
    
    status VARCHAR(20) DEFAULT 'active',
    
    -- Security
    mfa_enabled BOOLEAN DEFAULT FALSE,
    mfa_secret VARCHAR(255),
    password_changed_at TIMESTAMPTZ,
    failed_login_attempts INTEGER DEFAULT 0,
    locked_until TIMESTAMPTZ,
    
    -- SSO
    auth_provider VARCHAR(20),
    auth_provider_id VARCHAR(255),
    
    -- Preferences
    preferences JSONB DEFAULT '{}',
    notification_settings JSONB DEFAULT '{}',
    
    last_login TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(tenant_id, email)
);

-- Departments
CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    parent_id UUID REFERENCES departments(id),
    head_id UUID REFERENCES users(id),
    budget DECIMAL(15,2),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Locations
CREATE TABLE locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    name VARCHAR(100) NOT NULL,
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    is_remote BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Jobs/Requisitions
CREATE TABLE jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    
    title VARCHAR(255) NOT NULL,
    description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    
    department_id UUID REFERENCES departments(id),
    location_id UUID REFERENCES locations(id),
    employment_type VARCHAR(50), -- full-time, part-time, contract, intern
    work_mode VARCHAR(20), -- onsite, remote, hybrid
    
    experience_min INTEGER,
    experience_max INTEGER,
    salary_min DECIMAL(15,2),
    salary_max DECIMAL(15,2),
    salary_currency VARCHAR(3) DEFAULT 'USD',
    salary_visible BOOLEAN DEFAULT FALSE,
    
    -- Workflow
    workflow_id UUID,
    status VARCHAR(20) DEFAULT 'draft', -- draft, pending_approval, open, paused, closed
    approval_status VARCHAR(20) DEFAULT 'pending',
    approved_by UUID,
    approved_at TIMESTAMPTZ,
    
    -- Recruiting
    hiring_manager_id UUID REFERENCES users(id),
    recruiter_id UUID REFERENCES users(id),
    recruiter_team JSONB DEFAULT '[]',
    
    -- Limits
    max_candidates INTEGER,
    priority VARCHAR(20) DEFAULT 'normal',
    
    -- SEO
    meta_title VARCHAR(60),
    meta_description VARCHAR(160),
    
    -- Stats (denormalized)
    views_count INTEGER DEFAULT 0,
    applications_count INTEGER DEFAULT 0,
    
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    published_at TIMESTAMPTZ,
    closed_at TIMESTAMPTZ
);

-- Job Skills (Required)
CREATE TABLE job_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    skill_name VARCHAR(100) NOT NULL,
    skill_category VARCHAR(50),
    is_required BOOLEAN DEFAULT TRUE,
    proficiency_level VARCHAR(20), -- beginner, intermediate, advanced, expert
    weight DECIMAL(3,2) DEFAULT 1.0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Candidates
CREATE TABLE candidates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    
    email VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(50),
    location VARCHAR(255),
    current_company VARCHAR(255),
    current_title VARCHAR(255),
    linkedin_url VARCHAR(500),
    portfolio_url VARCHAR(500),
    github_url VARCHAR(500),
    
    -- Resume
    resume_url TEXT,
    resume_original_name VARCHAR(255),
    resume_content_type VARCHAR(100),
    
    -- Parsed Data
    resume_parsed JSONB DEFAULT '{}',
    skills JSONB DEFAULT '[]',
    experience JSONB DEFAULT '[]',
    education JSONB DEFAULT '[]',
    certifications JSONB DEFAULT '[]',
    languages JSONB DEFAULT '[]',
    
    -- AI Analysis
    ai_score DECIMAL(5,2),
    ai_analysis JSONB DEFAULT '{}',
    skill_gaps JSONB DEFAULT '[]',
    
    -- Source Tracking
    source VARCHAR(100),
    source_details JSONB DEFAULT '{}',
    referral_code VARCHAR(50),
    referred_by UUID,
    
    -- Status
    status VARCHAR(50) DEFAULT 'new',
    talent_pool BOOLEAN DEFAULT FALSE,
    blacklist BOOLEAN DEFAULT FALSE,
    blacklist_reason TEXT,
    
    -- GDPR
    consent_gdpr BOOLEAN DEFAULT FALSE,
    consent_marketing BOOLEAN DEFAULT FALSE,
    data_retention_until TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(tenant_id, email)
);

-- Candidate Documents
CREATE TABLE candidate_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    candidate_id UUID NOT NULL REFERENCES candidates(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL, -- resume, cover_letter, portfolio, certificate
    file_url TEXT NOT NULL,
    file_name VARCHAR(255),
    file_size INTEGER,
    mime_type VARCHAR(100),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Applications
CREATE TABLE applications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    job_id UUID NOT NULL REFERENCES jobs(id),
    candidate_id UUID NOT NULL REFERENCES candidates(id),
    
    -- Status
    status VARCHAR(50) DEFAULT 'applied',
    rejection_reason TEXT,
    rejection_stage VARCHAR(50),
    is_archived BOOLEAN DEFAULT FALSE,
    
    -- Workflow
    current_stage VARCHAR(50),
    stage_history JSONB DEFAULT '[]',
    
    -- Assignment
    assigned_to UUID REFERENCES users(id),
    
    -- AI Scoring
    match_score DECIMAL(5,2),
    ai_recommendation JSONB DEFAULT '{}',
    
    -- Screening
    screening_score DECIMAL(5,2),
    screening_notes TEXT,
    screened_by UUID,
    screened_at TIMESTAMPTZ,
    
    -- Timeline
    applied_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_contact_at TIMESTAMPTZ,
    
    -- Source
    source VARCHAR(100),
    utm_campaign VARCHAR(100),
    utm_source VARCHAR(100),
    utm_medium VARCHAR(100),
    
    UNIQUE(job_id, candidate_id)
);

-- Application Notes
CREATE TABLE application_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    application_id UUID NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id),
    content TEXT NOT NULL,
    is_private BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Application Attachments
CREATE TABLE application_attachments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    application_id UUID NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    uploaded_by UUID REFERENCES users(id),
    file_url TEXT NOT NULL,
    file_name VARCHAR(255),
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Interviews
CREATE TABLE interviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    application_id UUID NOT NULL REFERENCES applications(id),
    
    interview_type VARCHAR(50) NOT NULL, -- phone, video, onsite, technical, panel
    round_number INTEGER DEFAULT 1,
    title VARCHAR(255),
    description TEXT,
    
    -- Scheduling
    scheduled_at TIMESTAMPTZ NOT NULL,
    duration_minutes INTEGER DEFAULT 60,
    timezone VARCHAR(50),
    
    -- Location/Meeting
    location_id UUID,
    meeting_url VARCHAR(500),
    meeting_id VARCHAR(100),
    meeting_password VARCHAR(100),
    
    -- Participants
    interviewers JSONB DEFAULT '[]', -- array of user IDs
    organizer_id UUID REFERENCES users(id),
    
    -- Recording
    recording_enabled BOOLEAN DEFAULT FALSE,
    recording_url TEXT,
    recording_status VARCHAR(20), -- pending, recording, processed, failed
    
    -- Status
    status VARCHAR(20) DEFAULT 'scheduled', -- scheduled, in_progress, completed, cancelled, no_show
    cancellation_reason TEXT,
    
    -- Feedback
    feedback_deadline TIMESTAMPTZ,
    
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Interview Feedback
CREATE TABLE interview_feedback (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    interview_id UUID NOT NULL REFERENCES interviews(id) ON DELETE CASCADE,
    interviewer_id UUID NOT NULL REFERENCES users(id),
    
    -- Ratings
    overall_rating DECIMAL(3,2),
    technical_rating DECIMAL(3,2),
    communication_rating DECIMAL(3,2),
    culture_fit_rating DECIMAL(3,2),
    ratings JSONB DEFAULT '{}',
    
    -- Feedback
    strengths TEXT,
    concerns TEXT,
    notes TEXT,
    
    -- Recommendation
    recommendation VARCHAR(50) NOT NULL, -- strong_yes, yes, neutral, no, strong_no
    recommendation_notes TEXT,
    
    -- AI Analysis
    ai_sentiment JSONB,
    ai_key_moments JSONB,
    
    submitted_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tests
CREATE TABLE tests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL, -- mcq, coding, subjective, mixed
    
    -- Configuration
    duration_minutes INTEGER,
    passing_score DECIMAL(5,2),
    max_attempts INTEGER DEFAULT 1,
    randomize_questions BOOLEAN DEFAULT FALSE,
    randomize_options BOOLEAN DEFAULT FALSE,
    show_results IMMEDIATE, -- immediately, after_deadline, never
    allow Pause BOOLEAN DEFAULT FALSE,
    
    -- Proctoring
    proctoring_enabled BOOLEAN DEFAULT FALSE,
    proctoring_settings JSONB DEFAULT '{}',
    
    -- Questions
    questions JSONB DEFAULT '[]',
    tags JSONB DEFAULT '[]',
    
    -- Settings
    instructions TEXT,
    metadata JSONB DEFAULT '{}',
    
    status VARCHAR(20) DEFAULT 'draft',
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Test Questions (for question bank)
CREATE TABLE test_questions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    
    type VARCHAR(50) NOT NULL, -- mcq, coding, subjective
    category VARCHAR(100),
    difficulty VARCHAR(20), -- easy, medium, hard
    
    content JSONB NOT NULL, -- question text, options, test cases, etc.
    correct_answer JSONB,
    explanation TEXT,
    points DECIMAL(5,2) DEFAULT 1.0,
    
    tags JSONB DEFAULT '[]',
    metadata JSONB DEFAULT '{}',
    
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Test Assignments
CREATE TABLE test_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    test_id UUID NOT NULL REFERENCES tests(id),
    application_id UUID NOT NULL REFERENCES applications(id),
    
    -- Timing
    assigned_at TIMESTAMPTZ DEFAULT NOW(),
    started_at TIMESTAMPTZ,
    submitted_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ,
    
    -- Status
    status VARCHAR(20) DEFAULT 'assigned', -- assigned, in_progress, submitted, graded, expired
    attempt_number INTEGER DEFAULT 1,
    
    -- Technical
    ip_address INET,
    user_agent TEXT,
    browser_fingerprint VARCHAR(256),
    
    -- Proctoring Events
    proctoring_events JSONB DEFAULT '[]',
    tab_switch_count INTEGER DEFAULT 0,
    face_detected BOOLEAN DEFAULT TRUE,
    
    -- Scoring
    score DECIMAL(5,2),
    passed BOOLEAN,
    grading_status VARCHAR(20),
    ai_score JSONB,
    
    -- Responses
    responses JSONB DEFAULT '{}',
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Offers
CREATE TABLE offers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    application_id UUID NOT NULL REFERENCES applications(id),
    
    -- Compensation
    salary DECIMAL(15,2) NOT NULL,
    salary_currency VARCHAR(3) DEFAULT 'USD',
    salary_frequency VARCHAR(20) DEFAULT 'yearly',
    
    -- Benefits
    benefits JSONB DEFAULT '{}',
    signing_bonus DECIMAL(15,2),
    equity JSONB DEFAULT '{}',
    
    -- Terms
    start_date DATE NOT NULL,
    expiry_date DATE,
    notice_period INTEGER,
    
    -- Documents
    offer_letter_url TEXT,
    
    -- Status
    status VARCHAR(20) DEFAULT 'draft', -- draft, pending_approval, approved, sent, accepted, declined, expired, withdrawn
    rejection_reason TEXT,
    
    -- Approval
    approval_status VARCHAR(20) DEFAULT 'pending',
    approved_by UUID,
    approved_at TIMESTAMPTZ,
    
    -- Workflow
    workflow_id UUID,
    
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Offer Approvals (multi-level)
CREATE TABLE offer_approvals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    offer_id UUID NOT NULL REFERENCES offers(id) ON DELETE CASCADE,
    approver_id UUID REFERENCES users(id),
    approver_role VARCHAR(50),
    
    status VARCHAR(20) DEFAULT 'pending', -- pending, approved, rejected
    decision TEXT,
    decision_at TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Workflows
CREATE TABLE workflows (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    
    name VARCHAR(100) NOT NULL,
    description TEXT,
    entity_type VARCHAR(50) NOT NULL, -- job, application, offer
    
    stages JSONB NOT NULL, -- array of stage definitions
    
    conditions JSONB DEFAULT '[]',
    sla_config JSONB DEFAULT '{}',
    
    is_active BOOLEAN DEFAULT TRUE,
    is_default BOOLEAN DEFAULT FALSE,
    
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Workflow Instances
CREATE TABLE workflow_instances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workflow_id UUID NOT NULL REFERENCES workflows(id),
    entity_type VARCHAR(50) NOT NULL,
    entity_id UUID NOT NULL,
    
    current_stage VARCHAR(50),
    stage_history JSONB DEFAULT '[]',
    
    status VARCHAR(20) DEFAULT 'active',
    completed_at TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Notifications
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    user_id UUID NOT NULL REFERENCES users(id),
    
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT,
    
    entity_type VARCHAR(50),
    entity_id UUID,
    
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMPTZ,
    
    channel VARCHAR(20) DEFAULT 'in_app', -- in_app, email, sms, push
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Audit Logs
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    user_id UUID,
    
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id UUID,
    
    old_value JSONB,
    new_value JSONB,
    
    ip_address INET,
    user_agent TEXT,
    device_fingerprint VARCHAR(256),
    location VARCHAR(100),
    
    metadata JSONB DEFAULT '{}',
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- Analytics Events
CREATE TABLE analytics_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    
    event_type VARCHAR(100) NOT NULL,
    event_category VARCHAR(50),
    
    user_id UUID,
    entity_type VARCHAR(50),
    entity_id UUID,
    
    properties JSONB DEFAULT '{}',
    session_id VARCHAR(100),
    ip_address INET,
    
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- INDEXES
-- ============================================================================

-- Tenant isolation indexes
CREATE INDEX idx_users_tenant ON users(tenant_id);
CREATE INDEX idx_jobs_tenant ON jobs(tenant_id);
CREATE INDEX idx_candidates_tenant ON candidates(tenant_id);
CREATE INDEX idx_applications_tenant ON applications(tenant_id);
CREATE INDEX idx_interviews_tenant ON interviews(tenant_id);
CREATE INDEX idx_tests_tenant ON tests(tenant_id);
CREATE INDEX idx_offers_tenant ON offers(tenant_id);
CREATE INDEX idx_audit_logs_tenant_timestamp ON audit_logs(tenant_id, timestamp);
CREATE INDEX idx_analytics_events_tenant_timestamp ON analytics_events(tenant_id, timestamp);

-- Foreign key indexes
CREATE INDEX idx_applications_job ON applications(job_id);
CREATE INDEX idx_applications_candidate ON applications(candidate_id);
CREATE INDEX idx_applications_status ON applications(status);
CREATE INDEX idx_interviews_application ON interviews(application_id);
CREATE INDEX idx_interviews_scheduled ON interviews(scheduled_at);
CREATE INDEX idx_test_assignments_application ON test_assignments(application_id);
CREATE INDEX idx_offers_application ON offers(application_id);
CREATE INDEX idx_notifications_user_read ON notifications(user_id, is_read);

-- Full-text search indexes
CREATE INDEX idx_jobs_search ON jobs USING gin(to_tsvector('english', title || ' ' || COALESCE(description, '')));
CREATE INDEX idx_candidates_search ON candidates USING gin(to_tsvector('english', first_name || ' ' || last_name || ' ' || COALESCE(linkedin_url, '')));

-- ============================================================================
-- POLICIES (Row-level security)
-- ============================================================================

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE candidates ENABLE ROW LEVEL SECURITY;
ALTER TABLE applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE interviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE tests ENABLE ROW LEVEL SECURITY;
ALTER TABLE offers ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;

-- Tenant isolation policy
CREATE POLICY tenant_isolation_users ON users
    FOR ALL USING (tenant_id = current_setting('app.tenant_id', true)::uuid);

CREATE POLICY tenant_isolation_jobs ON jobs
    FOR ALL USING (tenant_id = current_setting('app.tenant_id', true)::uuid);

CREATE POLICY tenant_isolation_candidates ON candidates
    FOR ALL USING (tenant_id = current_setting('app.tenant_id', true)::uuid);

-- ============================================================================
-- FUNCTIONS & TRIGGERS
-- ============================================================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply to all tables with updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_jobs_updated_at BEFORE UPDATE ON jobs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_candidates_updated_at BEFORE UPDATE ON candidates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_applications_updated_at BEFORE UPDATE ON applications
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_interviews_updated_at BEFORE UPDATE ON interviews
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_tests_updated_at BEFORE UPDATE ON tests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_offers_updated_at BEFORE UPDATE ON offers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Application status history
CREATE OR REPLACE FUNCTION update_application_stage_history()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status != NEW.status OR OLD.current_stage != NEW.current_stage THEN
        NEW.stage_history = JSONB_SET(
            COALESCE(NEW.stage_history, '[]'::jsonb),
            '{' || array_length(COALESCE(NEW.stage_history, '[]'::jsonb), 1) || '}',
            jsonb_build_object(
                'status', NEW.status,
                'stage', NEW.current_stage,
                'changed_at', NOW()::text,
                'changed_by', NEW.assigned_to
            )
        );
    END IF;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER application_stage_history BEFORE UPDATE ON applications
    FOR EACH ROW EXECUTE FUNCTION update_application_stage_history();

-- Increment job application count
CREATE OR REPLACE FUNCTION increment_job_applications()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'applied' AND OLD.status != 'applied' THEN
        UPDATE jobs SET applications_count = applications_count + 1 WHERE id = NEW.job_id;
    END IF;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER application_count_trigger AFTER INSERT ON applications
    FOR EACH ROW EXECUTE FUNCTION increment_job_applications();
