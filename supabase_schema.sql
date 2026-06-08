-- ============================================
-- LoveApp 数据库初始化脚本（幂等，可重复执行）
-- 在 Supabase SQL Editor 中一次性运行
-- ============================================

-- 1. profiles 表（扩展 auth.users）
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nickname TEXT,
  mood_emoji TEXT DEFAULT '😊',
  couple_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. 有则更新，无则新增外键约束
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'couple_user1_id_fkey') THEN
    ALTER TABLE public.couple ADD CONSTRAINT couple_user1_id_fkey FOREIGN KEY (user1_id) REFERENCES public.profiles(id) ON DELETE SET NULL;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'couple_user2_id_fkey') THEN
    ALTER TABLE public.couple ADD CONSTRAINT couple_user2_id_fkey FOREIGN KEY (user2_id) REFERENCES public.profiles(id) ON DELETE SET NULL;
  END IF;
END $$;

-- 3. 用户注册时自动创建 profile
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, nickname)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'nickname', '新用户'));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 4. couple 表（情侣关系）
CREATE TABLE IF NOT EXISTS public.couple (
  id BIGSERIAL PRIMARY KEY,
  start_date TEXT NOT NULL,
  user1_id UUID,
  user2_id UUID,
  pair_code TEXT UNIQUE NOT NULL,
  pair_code_expiry TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. note 表（小纸条）
CREATE TABLE IF NOT EXISTS public.note (
  id BIGSERIAL PRIMARY KEY,
  from_user_id UUID NOT NULL,
  from_user_name TEXT,
  to_user_id UUID NOT NULL,
  content TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  is_starred BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 补加 from_user_name 列（兼容已存在的表）
ALTER TABLE public.note ADD COLUMN IF NOT EXISTS from_user_name TEXT;

-- 6. anniversary 表（纪念日）
CREATE TABLE IF NOT EXISTS public.anniversary (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  date TIMESTAMPTZ NOT NULL,
  repeat_type TEXT DEFAULT 'yearly',
  reminder_days INT DEFAULT 3,
  couple_id TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. photo 表（回忆墙）
CREATE TABLE IF NOT EXISTS public.photo (
  id BIGSERIAL PRIMARY KEY,
  url TEXT NOT NULL,
  caption TEXT,
  user_id UUID NOT NULL,
  couple_id TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. diary 表（恋爱日记）
CREATE TABLE IF NOT EXISTS public.diary (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL,
  couple_id TEXT NOT NULL,
  content TEXT NOT NULL,
  mood_emoji TEXT DEFAULT '😊',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 9. 启用 Realtime（实时纸条推送）
DO $$
BEGIN
  -- 把需要实时的表加到 publication（幂等，不会重复添加）
  PERFORM 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'note';
  IF NOT FOUND THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE note;
  END IF;
END $$;

-- 10. RLS 安全策略（DO 块避免重复创建报错）
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.photo ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diary ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.couple ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.note ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.anniversary ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'profiles_select' AND tablename = 'profiles') THEN
    CREATE POLICY "profiles_select" ON public.profiles FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'profiles_update' AND tablename = 'profiles') THEN
    CREATE POLICY "profiles_update" ON public.profiles FOR UPDATE USING (auth.uid() = id);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'couple_select' AND tablename = 'couple') THEN
    CREATE POLICY "couple_select" ON public.couple FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'couple_insert' AND tablename = 'couple') THEN
    CREATE POLICY "couple_insert" ON public.couple FOR INSERT WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'couple_update' AND tablename = 'couple') THEN
    CREATE POLICY "couple_update" ON public.couple FOR UPDATE USING (true);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'note_select' AND tablename = 'note') THEN
    CREATE POLICY "note_select" ON public.note FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'note_insert' AND tablename = 'note') THEN
    CREATE POLICY "note_insert" ON public.note FOR INSERT WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'note_update' AND tablename = 'note') THEN
    CREATE POLICY "note_update" ON public.note FOR UPDATE USING (true);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'anniversary_select' AND tablename = 'anniversary') THEN
    CREATE POLICY "anniversary_select" ON public.anniversary FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'anniversary_insert' AND tablename = 'anniversary') THEN
    CREATE POLICY "anniversary_insert" ON public.anniversary FOR INSERT WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'anniversary_delete' AND tablename = 'anniversary') THEN
    CREATE POLICY "anniversary_delete" ON public.anniversary FOR DELETE USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'photo_select' AND tablename = 'photo') THEN
    CREATE POLICY "photo_select" ON public.photo FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'photo_insert' AND tablename = 'photo') THEN
    CREATE POLICY "photo_insert" ON public.photo FOR INSERT WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'photo_delete' AND tablename = 'photo') THEN
    CREATE POLICY "photo_delete" ON public.photo FOR DELETE USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'diary_select' AND tablename = 'diary') THEN
    CREATE POLICY "diary_select" ON public.diary FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'diary_insert' AND tablename = 'diary') THEN
    CREATE POLICY "diary_insert" ON public.diary FOR INSERT WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'diary_delete' AND tablename = 'diary') THEN
    CREATE POLICY "diary_delete" ON public.diary FOR DELETE USING (auth.uid() = user_id);
  END IF;
END $$;
