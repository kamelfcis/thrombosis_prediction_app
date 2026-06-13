-- ============================================================
-- Thrombosis Prediction System - Supabase Database Schema
-- ============================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- USERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  gender TEXT CHECK (gender IN ('male', 'female', 'other')),
  age INTEGER CHECK (age > 0 AND age < 150),
  height NUMERIC(5,2),
  weight NUMERIC(5,2),
  profile_image TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile" ON public.users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.users
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON public.users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- ============================================================
-- MEDICAL PROFILES TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.medical_profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  bmi NUMERIC(5,2),
  smoking_status TEXT CHECK (smoking_status IN ('never', 'former', 'current')),
  diabetes BOOLEAN DEFAULT FALSE,
  hypertension BOOLEAN DEFAULT FALSE,
  heart_disease BOOLEAN DEFAULT FALSE,
  previous_thrombosis BOOLEAN DEFAULT FALSE,
  family_history BOOLEAN DEFAULT FALSE,
  surgeries_history TEXT,
  medications TEXT,
  blood_type TEXT CHECK (blood_type IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  allergies TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)
);

ALTER TABLE public.medical_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own medical profile" ON public.medical_profiles
  FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- THROMBOSIS PREDICTIONS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.thrombosis_predictions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  risk_score NUMERIC(5,2) NOT NULL CHECK (risk_score >= 0 AND risk_score <= 100),
  risk_level TEXT NOT NULL CHECK (risk_level IN ('low', 'moderate', 'high', 'critical')),
  ai_confidence NUMERIC(5,2) CHECK (ai_confidence >= 0 AND ai_confidence <= 100),
  blood_pressure_systolic INTEGER,
  blood_pressure_diastolic INTEGER,
  d_dimer NUMERIC(8,3),
  cholesterol NUMERIC(6,2),
  oxygen_level NUMERIC(5,2),
  heart_rate INTEGER,
  age INTEGER,
  gender TEXT,
  bmi NUMERIC(5,2),
  smoking_status TEXT,
  diabetes BOOLEAN DEFAULT FALSE,
  hypertension BOOLEAN DEFAULT FALSE,
  previous_thrombosis BOOLEAN DEFAULT FALSE,
  family_history BOOLEAN DEFAULT FALSE,
  prediction_result TEXT,
  recommendations TEXT,
  ai_explanation TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.thrombosis_predictions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own predictions" ON public.thrombosis_predictions
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_predictions_user_id ON public.thrombosis_predictions(user_id);
CREATE INDEX idx_predictions_created_at ON public.thrombosis_predictions(created_at DESC);
CREATE INDEX idx_predictions_risk_level ON public.thrombosis_predictions(risk_level);

-- ============================================================
-- HEALTH LOGS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.health_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  blood_pressure_systolic INTEGER,
  blood_pressure_diastolic INTEGER,
  heart_rate INTEGER,
  oxygen_level NUMERIC(5,2),
  weight NUMERIC(5,2),
  temperature NUMERIC(4,1),
  blood_glucose NUMERIC(6,2),
  steps_count INTEGER,
  sleep_hours NUMERIC(4,2),
  symptoms TEXT[],
  notes TEXT,
  mood TEXT CHECK (mood IN ('excellent','good','fair','poor','terrible')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.health_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own health logs" ON public.health_logs
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_health_logs_user_id ON public.health_logs(user_id);
CREATE INDEX idx_health_logs_created_at ON public.health_logs(created_at DESC);

-- ============================================================
-- REMINDERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.reminders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  reminder_time TIMESTAMPTZ NOT NULL,
  reminder_type TEXT CHECK (reminder_type IN ('medication','checkup','exercise','hydration','custom')) DEFAULT 'custom',
  is_recurring BOOLEAN DEFAULT FALSE,
  recurrence_pattern TEXT,
  is_completed BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.reminders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own reminders" ON public.reminders
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_reminders_user_id ON public.reminders(user_id);
CREATE INDEX idx_reminders_reminder_time ON public.reminders(reminder_time);

-- ============================================================
-- REPORTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  report_url TEXT,
  ai_summary TEXT,
  report_type TEXT CHECK (report_type IN ('prediction','health','comprehensive')) DEFAULT 'comprehensive',
  prediction_id UUID REFERENCES public.thrombosis_predictions(id),
  generated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own reports" ON public.reports
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_reports_user_id ON public.reports(user_id);

-- ============================================================
-- CHATBOT MESSAGES TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.chatbot_messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  session_id UUID DEFAULT uuid_generate_v4(),
  sender TEXT NOT NULL CHECK (sender IN ('user', 'ai')),
  message TEXT NOT NULL,
  message_type TEXT CHECK (message_type IN ('text','voice','image')) DEFAULT 'text',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.chatbot_messages ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own chat messages" ON public.chatbot_messages
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_chat_user_id ON public.chatbot_messages(user_id);
CREATE INDEX idx_chat_session_id ON public.chatbot_messages(session_id);
CREATE INDEX idx_chat_created_at ON public.chatbot_messages(created_at DESC);

-- ============================================================
-- NOTIFICATIONS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  notification_type TEXT CHECK (notification_type IN ('reminder','alert','info','result')) DEFAULT 'info',
  data JSONB,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own notifications" ON public.notifications
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX idx_notifications_is_read ON public.notifications(is_read);

-- ============================================================
-- EMERGENCY CONTACTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS public.emergency_contacts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  relationship TEXT NOT NULL,
  is_primary BOOLEAN DEFAULT FALSE,
  email TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.emergency_contacts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own emergency contacts" ON public.emergency_contacts
  FOR ALL USING (auth.uid() = user_id);

CREATE INDEX idx_emergency_contacts_user_id ON public.emergency_contacts(user_id);

-- ============================================================
-- TRIGGERS: auto update updated_at
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_medical_profiles_updated_at BEFORE UPDATE ON public.medical_profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================
-- REALTIME: Enable realtime for key tables
-- ============================================================
ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE public.chatbot_messages;
ALTER PUBLICATION supabase_realtime ADD TABLE public.health_logs;
ALTER PUBLICATION supabase_realtime ADD TABLE public.thrombosis_predictions;

-- ============================================================
-- STORAGE: Create bucket for profile images and reports
-- ============================================================
INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true) ON CONFLICT DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('reports', 'reports', false) ON CONFLICT DO NOTHING;

CREATE POLICY "Avatar images are publicly accessible" ON storage.objects
  FOR SELECT USING (bucket_id = 'avatars');

CREATE POLICY "Users can upload own avatar" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can access own reports" ON storage.objects
  FOR ALL USING (bucket_id = 'reports' AND auth.uid()::text = (storage.foldername(name))[1]);
