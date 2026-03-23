-- İmanPower — Supabase Database Migration
-- Version: 001_initial_schema
-- Description: Complete initial schema with RLS policies

-- ================================================================
-- 1. PROFILES
-- ================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, display_name)
  VALUES (new.id, new.raw_user_meta_data->>'display_name');
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ================================================================
-- 2. USER PREFERENCES
-- ================================================================
CREATE TABLE IF NOT EXISTS public.user_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  theme_mode TEXT NOT NULL DEFAULT 'dark',
  language TEXT NOT NULL DEFAULT 'tr',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id)
);

ALTER TABLE public.user_preferences ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own preferences" ON public.user_preferences
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- 3. PRAYER SETTINGS
-- ================================================================
CREATE TABLE IF NOT EXISTS public.prayer_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  calculation_method TEXT NOT NULL DEFAULT 'turkey',
  madhab TEXT NOT NULL DEFAULT 'hanafi',
  saved_city TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  timezone TEXT,
  high_latitude_rule TEXT DEFAULT 'middle_of_the_night',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id)
);

ALTER TABLE public.prayer_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own prayer settings" ON public.prayer_settings
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- 4. REFLECTIONS
-- ================================================================
CREATE TABLE IF NOT EXISTS public.reflections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  note TEXT NOT NULL,
  mood_tag TEXT,
  intention TEXT,
  reflection_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_reflections_user_date ON public.reflections(user_id, reflection_date DESC);

ALTER TABLE public.reflections ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own reflections" ON public.reflections
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- 5. DHIKR PRESETS
-- ================================================================
CREATE TABLE IF NOT EXISTS public.dhikr_presets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  arabic_text TEXT,
  target_count INT NOT NULL DEFAULT 33,
  is_system BOOLEAN NOT NULL DEFAULT false,
  sort_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.dhikr_presets ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read system presets" ON public.dhikr_presets
  FOR SELECT USING (is_system = true OR auth.uid() = user_id);

CREATE POLICY "Users can manage own presets" ON public.dhikr_presets
  FOR ALL USING (auth.uid() = user_id AND is_system = false);

-- ================================================================
-- 6. DHIKR SESSIONS
-- ================================================================
CREATE TABLE IF NOT EXISTS public.dhikr_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  preset_id UUID REFERENCES public.dhikr_presets(id) ON DELETE SET NULL,
  dhikr_name TEXT NOT NULL,
  count INT NOT NULL DEFAULT 0,
  target INT NOT NULL DEFAULT 33,
  completed BOOLEAN NOT NULL DEFAULT false,
  session_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_dhikr_sessions_user_date ON public.dhikr_sessions(user_id, session_date DESC);

ALTER TABLE public.dhikr_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own sessions" ON public.dhikr_sessions
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- 7. CONTENT CARDS
-- ================================================================
CREATE TABLE IF NOT EXISTS public.content_cards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  content_type TEXT NOT NULL CHECK (content_type IN ('dua', 'ayet', 'hadis', 'inspiration')),
  title TEXT NOT NULL,
  arabic_text TEXT,
  translation TEXT NOT NULL,
  source TEXT,
  category TEXT,
  language TEXT NOT NULL DEFAULT 'tr',
  is_active BOOLEAN NOT NULL DEFAULT true,
  sort_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.content_cards ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Content cards are readable by all" ON public.content_cards
  FOR SELECT USING (is_active = true);

-- ================================================================
-- 8. USER FAVORITES
-- ================================================================
CREATE TABLE IF NOT EXISTS public.user_favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  content_card_id UUID NOT NULL REFERENCES public.content_cards(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, content_card_id)
);

ALTER TABLE public.user_favorites ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own favorites" ON public.user_favorites
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- 9. NOTIFICATION PREFERENCES
-- ================================================================
CREATE TABLE IF NOT EXISTS public.notification_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  fajr_enabled BOOLEAN NOT NULL DEFAULT true,
  fajr_type TEXT NOT NULL DEFAULT 'normal',
  fajr_offset_minutes INT NOT NULL DEFAULT 0,
  sunrise_enabled BOOLEAN NOT NULL DEFAULT false,
  dhuhr_enabled BOOLEAN NOT NULL DEFAULT true,
  dhuhr_type TEXT NOT NULL DEFAULT 'normal',
  asr_enabled BOOLEAN NOT NULL DEFAULT true,
  asr_type TEXT NOT NULL DEFAULT 'normal',
  maghrib_enabled BOOLEAN NOT NULL DEFAULT true,
  maghrib_type TEXT NOT NULL DEFAULT 'normal',
  isha_enabled BOOLEAN NOT NULL DEFAULT true,
  isha_type TEXT NOT NULL DEFAULT 'normal',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id)
);

ALTER TABLE public.notification_preferences ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own notification prefs" ON public.notification_preferences
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- 10. CONSISTENCY SNAPSHOTS
-- ================================================================
CREATE TABLE IF NOT EXISTS public.consistency_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  snapshot_date DATE NOT NULL DEFAULT CURRENT_DATE,
  prayers_completed INT NOT NULL DEFAULT 0,
  dhikr_completed BOOLEAN NOT NULL DEFAULT false,
  reflection_written BOOLEAN NOT NULL DEFAULT false,
  content_read BOOLEAN NOT NULL DEFAULT false,
  score DOUBLE PRECISION NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, snapshot_date)
);

CREATE INDEX idx_consistency_user_date ON public.consistency_snapshots(user_id, snapshot_date DESC);

ALTER TABLE public.consistency_snapshots ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own snapshots" ON public.consistency_snapshots
  FOR ALL USING (auth.uid() = user_id);

-- ================================================================
-- SEED DATA: System Dhikr Presets
-- ================================================================
INSERT INTO public.dhikr_presets (name, arabic_text, target_count, is_system, sort_order) VALUES
  ('Sübhanallah', 'سُبْحَانَ اللّٰهِ', 33, true, 1),
  ('Elhamdülillah', 'اَلْحَمْدُ لِلّٰهِ', 33, true, 2),
  ('Allahü Ekber', 'اَللّٰهُ أَكْبَرُ', 33, true, 3),
  ('Lâ ilâhe illallah', 'لَا إِلَهَ إِلَّا اللّٰهُ', 100, true, 4),
  ('Estağfirullah', 'أَسْتَغْفِرُ اللّٰهَ', 100, true, 5),
  ('Salavat', 'اَللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 100, true, 6);

-- ================================================================
-- SEED DATA: Sample Content Cards
-- ================================================================
INSERT INTO public.content_cards (content_type, title, arabic_text, translation, category) VALUES
  ('dua', 'Sabah Duası', 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ', 'Sabaha eriştik, mülk de Allah''a aittir.', 'Sabah'),
  ('dua', 'Eve Girerken', 'بِسْمِ اللَّهِ وَلَجْنَا', 'Allah''ın adıyla girdik, Allah''ın adıyla çıktık.', 'Günlük'),
  ('ayet', 'Bakara 286', 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا', 'Allah hiçbir kimseye gücünün üstünde bir yük yüklemez.', 'Ayet'),
  ('hadis', 'Güzel Ahlak', NULL, 'Sizin en hayırlılarınız ahlakça en güzel olanlarınızdır. — Buhârî', 'Hadis'),
  ('inspiration', 'Günlük İlham', NULL, 'Her yeni gün, yeni bir başlangıç fırsatıdır. Niyetini tazele.', 'İlham');

-- ================================================================
-- Updated_at trigger function
-- ================================================================
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at triggers
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_user_preferences_updated_at BEFORE UPDATE ON public.user_preferences FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_prayer_settings_updated_at BEFORE UPDATE ON public.prayer_settings FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_reflections_updated_at BEFORE UPDATE ON public.reflections FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_dhikr_presets_updated_at BEFORE UPDATE ON public.dhikr_presets FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_content_cards_updated_at BEFORE UPDATE ON public.content_cards FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER update_notification_prefs_updated_at BEFORE UPDATE ON public.notification_preferences FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
