-- =============================================================================
-- SnapRecipe Database Schema, RLS Policies, RPC & Seed Data
-- Target: Supabase PostgreSQL (Free Plan)
-- Jalankan seluruh skrip ini di Supabase SQL Editor.
-- =============================================================================

-- Ekstensi UUID (biasanya sudah aktif di Supabase)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =============================================================================
-- 1. TABEL UTAMA
-- =============================================================================

-- Profil pengguna (1:1 dengan auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name text NOT NULL DEFAULT 'Pengguna SnapRecipe',
  email text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Master bahan makanan
CREATE TABLE IF NOT EXISTS public.ingredients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  category text NOT NULL CHECK (
    category IN ('protein', 'sayuran', 'bumbu', 'pelengkap', 'karbohidrat')
  ),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Master resep
CREATE TABLE IF NOT EXISTS public.recipes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  image_url text,
  cook_time_minutes integer NOT NULL CHECK (cook_time_minutes > 0),
  servings integer NOT NULL DEFAULT 1 CHECK (servings > 0),
  difficulty text NOT NULL DEFAULT 'mudah' CHECK (
    difficulty IN ('mudah', 'sedang', 'sulit')
  ),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Relasi bahan per resep (utama vs opsional)
CREATE TABLE IF NOT EXISTS public.recipe_ingredients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  recipe_id uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
  ingredient_id uuid NOT NULL REFERENCES public.ingredients(id) ON DELETE CASCADE,
  quantity_text text NOT NULL,
  is_optional boolean NOT NULL DEFAULT false,
  UNIQUE (recipe_id, ingredient_id)
);

-- Langkah memasak berurutan
CREATE TABLE IF NOT EXISTS public.recipe_steps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  recipe_id uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
  step_number integer NOT NULL CHECK (step_number > 0),
  instruction text NOT NULL,
  UNIQUE (recipe_id, step_number)
);

-- Isi kulkas / pantry milik masing-masing pengguna
CREATE TABLE IF NOT EXISTS public.user_pantry (
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  ingredient_id uuid NOT NULL REFERENCES public.ingredients(id) ON DELETE CASCADE,
  added_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, ingredient_id)
);

-- Resep favorit / bookmark pengguna
CREATE TABLE IF NOT EXISTS public.bookmarks (
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  recipe_id uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, recipe_id)
);

-- Riwayat memasak pengguna (mencatat setiap sesi selesai memasak)
CREATE TABLE IF NOT EXISTS public.cooking_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  recipe_id uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
  cooked_at timestamptz NOT NULL DEFAULT now()
);

-- =============================================================================
-- 2. INDEKS PERFORMA
-- =============================================================================

CREATE INDEX IF NOT EXISTS idx_recipe_ingredients_recipe_id
  ON public.recipe_ingredients(recipe_id);

CREATE INDEX IF NOT EXISTS idx_recipe_ingredients_ingredient_id
  ON public.recipe_ingredients(ingredient_id);

CREATE INDEX IF NOT EXISTS idx_recipe_steps_recipe_id
  ON public.recipe_steps(recipe_id, step_number);

CREATE INDEX IF NOT EXISTS idx_user_pantry_user_id
  ON public.user_pantry(user_id);

CREATE INDEX IF NOT EXISTS idx_bookmarks_user_created
  ON public.bookmarks(user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_cooking_history_user_cooked_at
  ON public.cooking_history(user_id, cooked_at DESC);

-- =============================================================================
-- 3. TRIGGER OTOMATIS PEMBUATAN PROFIL SAAT SIGN UP
-- =============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, email)
  VALUES (
    NEW.id,
    COALESCE(
      NULLIF(TRIM(NEW.raw_user_meta_data ->> 'full_name'), ''),
      split_part(COALESCE(NEW.email, 'Pengguna'), '@', 1)
    ),
    COALESCE(NEW.email, '')
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- =============================================================================
-- 4. ROW LEVEL SECURITY (RLS)
-- =============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_pantry ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookmarks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cooking_history ENABLE ROW LEVEL SECURITY;

-- Master data (read-only untuk user terautentikasi)
DROP POLICY IF EXISTS "Ingredients readable by authenticated users" ON public.ingredients;
CREATE POLICY "Ingredients readable by authenticated users"
  ON public.ingredients FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Recipes readable by authenticated users" ON public.recipes;
CREATE POLICY "Recipes readable by authenticated users"
  ON public.recipes FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Recipe ingredients readable by authenticated users" ON public.recipe_ingredients;
CREATE POLICY "Recipe ingredients readable by authenticated users"
  ON public.recipe_ingredients FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Recipe steps readable by authenticated users" ON public.recipe_steps;
CREATE POLICY "Recipe steps readable by authenticated users"
  ON public.recipe_steps FOR SELECT
  TO authenticated
  USING (true);

-- Profiles: hanya pemilik akun yang dapat melihat & memperbarui profilnya
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
CREATE POLICY "Users can view own profile"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- User Pantry: hanya pemilik akun yang bisa membaca, menambah, dan menghapus
DROP POLICY IF EXISTS "Users can view own pantry" ON public.user_pantry;
CREATE POLICY "Users can view own pantry"
  ON public.user_pantry FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own pantry" ON public.user_pantry;
CREATE POLICY "Users can insert own pantry"
  ON public.user_pantry FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own pantry" ON public.user_pantry;
CREATE POLICY "Users can delete own pantry"
  ON public.user_pantry FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- Bookmarks: hanya pemilik akun
DROP POLICY IF EXISTS "Users can view own bookmarks" ON public.bookmarks;
CREATE POLICY "Users can view own bookmarks"
  ON public.bookmarks FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own bookmarks" ON public.bookmarks;
CREATE POLICY "Users can insert own bookmarks"
  ON public.bookmarks FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own bookmarks" ON public.bookmarks;
CREATE POLICY "Users can delete own bookmarks"
  ON public.bookmarks FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- Cooking History: hanya pemilik akun
DROP POLICY IF EXISTS "Users can view own cooking history" ON public.cooking_history;
CREATE POLICY "Users can view own cooking history"
  ON public.cooking_history FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own cooking history" ON public.cooking_history;
CREATE POLICY "Users can insert own cooking history"
  ON public.cooking_history FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own cooking history" ON public.cooking_history;
CREATE POLICY "Users can delete own cooking history"
  ON public.cooking_history FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- =============================================================================
-- 5. SUPABASE STORAGE BUCKET & POLICY (FOTO RESEP)
-- =============================================================================

INSERT INTO storage.buckets (id, name, public)
VALUES ('recipe-images', 'recipe-images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public read access for recipe images" ON storage.objects;
CREATE POLICY "Public read access for recipe images"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'recipe-images');

-- =============================================================================
-- 6. POSTGRESQL RPC FUNCTION: SMART MATCH & MODE HEMAT KOS
-- =============================================================================

CREATE OR REPLACE FUNCTION public.match_recipes(
  p_hemat_kos boolean DEFAULT false,
  p_search text DEFAULT NULL
)
RETURNS TABLE (
  id uuid,
  title text,
  description text,
  image_url text,
  cook_time_minutes integer,
  servings integer,
  difficulty text,
  total_main integer,
  matched_main integer,
  missing_main integer,
  matched_optional integer,
  match_percentage integer
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  WITH user_items AS (
    SELECT up.ingredient_id
    FROM public.user_pantry up
    WHERE up.user_id = auth.uid()
  ),
  recipe_stats AS (
    SELECT
      r.id,
      r.title,
      r.description,
      r.image_url,
      r.cook_time_minutes,
      r.servings,
      r.difficulty,
      COUNT(ri.id) FILTER (WHERE ri.is_optional = false)::integer AS total_main,
      COUNT(ri.id) FILTER (
        WHERE ri.is_optional = false AND ui.ingredient_id IS NOT NULL
      )::integer AS matched_main,
      COUNT(ri.id) FILTER (
        WHERE ri.is_optional = true AND ui.ingredient_id IS NOT NULL
      )::integer AS matched_optional
    FROM public.recipes r
    LEFT JOIN public.recipe_ingredients ri ON ri.recipe_id = r.id
    LEFT JOIN user_items ui ON ui.ingredient_id = ri.ingredient_id
    WHERE (
      p_search IS NULL
      OR TRIM(p_search) = ''
      OR r.title ILIKE '%' || TRIM(p_search) || '%'
    )
    GROUP BY r.id
  )
  SELECT
    rs.id,
    rs.title,
    rs.description,
    rs.image_url,
    rs.cook_time_minutes,
    rs.servings,
    rs.difficulty,
    rs.total_main,
    rs.matched_main,
    GREATEST(rs.total_main - rs.matched_main, 0)::integer AS missing_main,
    rs.matched_optional,
    CASE
      WHEN rs.total_main = 0 THEN 0
      ELSE ROUND((rs.matched_main::numeric / rs.total_main::numeric) * 100)::integer
    END AS match_percentage
  FROM recipe_stats rs
  WHERE (NOT p_hemat_kos OR rs.total_main <= 2)
  ORDER BY
    CASE
      WHEN rs.total_main = 0 THEN 0
      ELSE ROUND((rs.matched_main::numeric / rs.total_main::numeric) * 100)::integer
    END DESC,
    GREATEST(rs.total_main - rs.matched_main, 0) ASC,
    rs.matched_optional DESC,
    rs.cook_time_minutes ASC,
    rs.title ASC;
$$;

GRANT EXECUTE ON FUNCTION public.match_recipes(boolean, text) TO authenticated;

-- =============================================================================
-- 7. SEED DATA AWAL (BAHAN & RESEP INDONESIA)
-- =============================================================================

INSERT INTO public.ingredients (name, category) VALUES
  -- Protein
  ('Telur Ayam', 'protein'),
  ('Dada Ayam', 'protein'),
  ('Tempe', 'protein'),
  ('Tahu Putih', 'protein'),
  ('Sosis Sapi', 'protein'),
  ('Bakso Sapi', 'protein'),
  ('Ikan Teri', 'protein'),
  ('Kornet Sapi', 'protein'),
  -- Karbohidrat
  ('Nasi Putih', 'karbohidrat'),
  ('Mie Instan', 'karbohidrat'),
  ('Roti Tawar', 'karbohidrat'),
  ('Kentang', 'karbohidrat'),
  -- Sayuran
  ('Kangkung', 'sayuran'),
  ('Bayam', 'sayuran'),
  ('Wortel', 'sayuran'),
  ('Kol', 'sayuran'),
  ('Sawi Hijau', 'sayuran'),
  ('Tauge', 'sayuran'),
  ('Tomat', 'sayuran'),
  ('Daun Bawang', 'sayuran'),
  -- Bumbu
  ('Bawang Putih', 'bumbu'),
  ('Bawang Merah', 'bumbu'),
  ('Cabai Rawit', 'bumbu'),
  ('Cabai Merah', 'bumbu'),
  ('Garam', 'bumbu'),
  ('Gula Pasir', 'bumbu'),
  ('Merica Bubuk', 'bumbu'),
  -- Pelengkap
  ('Kecap Manis', 'pelengkap'),
  ('Saus Sambal', 'pelengkap'),
  ('Saus Tiram', 'pelengkap'),
  ('Minyak Goreng', 'pelengkap'),
  ('Mentega / Margarin', 'pelengkap')
ON CONFLICT (name) DO NOTHING;

-- Seed Resep (menggunakan CTE agar idempotent jika dijalankan ulang saat tabel kosong)
DO $$
DECLARE
  v_recipe_id uuid;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.recipes LIMIT 1) THEN

    -- 1. Telur Dadar Krispi Anak Kos (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Telur Dadar Krispi Anak Kos',
      'Menu penyelamat akhir bulan yang gurih, renyah di pinggir, dan hanya butuh 2 bahan utama.',
      NULL, 10, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Telur Ayam', '2 butir', false),
      ('Garam', '1/4 sdt', false),
      ('Daun Bawang', '1 batang', true),
      ('Cabai Rawit', '2 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Pecahkan telur ke dalam mangkuk, tambahkan garam (serta irisan daun bawang & cabai jika ada).'),
      (v_recipe_id, 2, 'Kocok lepas telur hingga berbusa agar hasil dadaran lebih mengembang.'),
      (v_recipe_id, 3, 'Panaskan minyak goreng secukupnya di wajan dengan api sedang-besar.'),
      (v_recipe_id, 4, 'Tuang kocokan telur dari agak tinggi, goreng hingga kedua sisi kecokelatan dan pinggirannya renyah.');

    -- 2. Nasi Goreng Kecap Hemat (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Nasi Goreng Kecap Hemat',
      'Nasi goreng kilat memanfaatkan nasi sisa semalam dan kecap manis.',
      NULL, 12, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Nasi Putih', '1 piring', false),
      ('Kecap Manis', '2 sdm', false),
      ('Telur Ayam', '1 butir', true),
      ('Bawang Putih', '2 siung', true),
      ('Sosis Sapi', '1 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Siapkan nasi putih dingin, urai gumpalannya agar mudah diaduk.'),
      (v_recipe_id, 2, 'Panaskan sedikit minyak, tumis bawang putih cincang dan telur orak-arik (jika memakai bahan pelengkap).'),
      (v_recipe_id, 3, 'Masukkan nasi putih lalu tambahkan kecap manis dan aduk rata dengan api besar.'),
      (v_recipe_id, 4, 'Masak hingga nasi beraroma harum dan sedikit berasap, lalu sajikan hangat.');

    -- 3. Tempe Orek Simpel (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tempe Orek Kecap Simpel',
      'Lauk tahan lama favorit anak kos, manis gurih dan cocok disantap bersama nasi hangat.',
      NULL, 15, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Tempe', '1/2 papan', false),
      ('Kecap Manis', '2 sdm', false),
      ('Bawang Merah', '3 siung', true),
      ('Bawang Putih', '2 siung', true),
      ('Cabai Merah', '2 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong tempe berbentuk dadu kecil atau korek api, lalu goreng setengah kering dan tiriskan.'),
      (v_recipe_id, 2, 'Tumis irisan bawang merah, bawang putih, dan cabai hingga layu harum (bila tersedia).'),
      (v_recipe_id, 3, 'Masukkan tempe goreng, tuangkan kecap manis dan sedikit air.'),
      (v_recipe_id, 4, 'Aduk rata hingga bumbu meresap dan menyusut, lalu angkat.');

    -- 4. Roti Panggang Mentega Telur (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Roti Panggang Telur Praktis',
      'Sarapan cepat 10 menit sebelum kuliah atau berangkat kerja.',
      NULL, 8, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Roti Tawar', '2 lembar', false),
      ('Telur Ayam', '1 butir', false),
      ('Mentega / Margarin', '1 sdm', true),
      ('Saus Sambal', '1 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Olesi roti tawar dengan margarin atau panaskan teflon anti lengket.'),
      (v_recipe_id, 2, 'Panggang roti hingga permukaannya kecokelatan dan renyah, lalu sisihkan.'),
      (v_recipe_id, 3, 'Goreng telur mata sapi atau orak-arik di teflon yang sama.'),
      (v_recipe_id, 4, 'Letakkan telur di atas roti, tambahkan saus sambal sesuai selera.');

    -- 5. Tumis Kangkung Bawang Putih
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tumis Kangkung Bawang Putih',
      'Sayuran segar hijau renyah dengan aroma bawang putih dan saus tiram.',
      NULL, 10, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Kangkung', '1 ikat', false),
      ('Bawang Putih', '3 siung', false),
      ('Saus Tiram', '1 sdm', false),
      ('Cabai Rawit', '3 buah', true),
      ('Garam', '1/4 sdt', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Petik daun dan batang muda kangkung, cuci bersih dengan air mengalir lalu tiriskan.'),
      (v_recipe_id, 2, 'Tumis bawang putih cincang (dan cabai jika suka pedas) dengan api sedang hingga harum.'),
      (v_recipe_id, 3, 'Besarkan api, masukkan kangkung lalu tuang saus tiram dan sedikit air.'),
      (v_recipe_id, 4, 'Aduk cepat sekitar 1-2 menit agar kangkung tetap hijau segar, lalu angkat.');

    -- 6. Mie Tek-Tek Kuah Spesial
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Mie Tek-Tek Kuah Hangat',
      'Olahan mie instan naik kelas dengan telur, sawi hijau, dan kuah gurih hangat.',
      NULL, 12, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Mie Instan', '1 bungkus', false),
      ('Telur Ayam', '1 butir', false),
      ('Sawi Hijau', '3 lembar', false),
      ('Bawang Putih', '2 siung', true),
      ('Cabai Rawit', '2 buah', true),
      ('Tomat', '1/2 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Tumis bawang putih geprek dan cabai sebentar di panci/wajan dengan sedikit minyak.'),
      (v_recipe_id, 2, 'Tuangkan 350 ml air lalu didihkan.'),
      (v_recipe_id, 3, 'Masukkan mie dan bumbu mie instan, lalu pecahkan telur ke dalam kuah tanpa terlalu banyak diaduk.'),
      (v_recipe_id, 4, 'Tambahkan potongan sawi hijau dan tomat di menit terakhir, masak hingga mie matang.');

    -- 7. Orak-Arik Telur Sosis
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Orak-Arik Telur Sosis',
      'Kombinasi protein praktis untuk bekal kerja maupun makan malam cepat.',
      NULL, 10, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Telur Ayam', '2 butir', false),
      ('Sosis Sapi', '2 buah', false),
      ('Bawang Putih', '2 siung', false),
      ('Saus Sambal', '1 sdm', true),
      ('Daun Bawang', '1 batang', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Iris serong sosis sapi dan cincang bawang putih.'),
      (v_recipe_id, 2, 'Tumis bawang putih dan potongan sosis hingga sosis mekar kecokelatan.'),
      (v_recipe_id, 3, 'Tuang kocokan telur, aduk orak-arik hingga matang lembut.'),
      (v_recipe_id, 4, 'Tambahkan daun bawang dan saus sambal jika suka, aduk sebentar dan sajikan.');

    -- 8. Tahu Krispi Saus Kecap Pedas
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tahu Goreng Saus Kecap Pedas',
      'Tahu goreng renyah disiram tumisan kecap pedas manis yang menggugah selera.',
      NULL, 15, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Tahu Putih', '4 kotak', false),
      ('Kecap Manis', '2 sdm', false),
      ('Cabai Rawit', '4 buah', false),
      ('Bawang Merah', '3 siung', true),
      ('Daun Bawang', '1 batang', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong tahu menjadi dadu sedang lalu goreng hingga permukaannya berkulit dan keemasan.'),
      (v_recipe_id, 2, 'Iris cabai rawit dan bawang merah, tumis sebentar atau campurkan langsung dalam mangkuk saus.'),
      (v_recipe_id, 3, 'Tambahkan kecap manis dan 2 sdm air hangat untuk membuat saus cocolan/siraman.'),
      (v_recipe_id, 4, 'Siram saus di atas tahu goreng selagi hangat dan taburi daun bawang.');

    -- 9. Sayur Bening Bayam Wortel
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Sayur Bening Bayam Wortel',
      'Menu rumahan ringan tanpa minyak yang segar dan menyehatkan.',
      NULL, 15, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Bayam', '1 ikat', false),
      ('Wortel', '1 buah', false),
      ('Bawang Merah', '3 siung', false),
      ('Garam', '1/2 sdt', false),
      ('Gula Pasir', '1/2 sdt', true),
      ('Tomat', '1/2 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Cuci bersih bayam, kupas dan iris tipis wortel, serta iris tipis bawang merah.'),
      (v_recipe_id, 2, 'Didihkan 600 ml air di panci bersama irisan bawang merah dan wortel hingga wortel empuk.'),
      (v_recipe_id, 3, 'Masukkan daun bayam, garam, gula, dan potongan tomat.'),
      (v_recipe_id, 4, 'Masak singkat selama 1-2 menit agar bayam tidak terlalu layu, lalu matikan kompor.');

    -- 10. Ayam Tumis Saus Tiram
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Ayam Tumis Saus Tiram',
      'Potongan dada ayam empuk berbalut saus tiram gurih manis ala restoran.',
      NULL, 20, 2, 'sedang'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Dada Ayam', '200 gram', false),
      ('Saus Tiram', '2 sdm', false),
      ('Bawang Putih', '3 siung', false),
      ('Kecap Manis', '1 sdm', true),
      ('Merica Bubuk', '1/4 sdt', true),
      ('Wortel', '1/2 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong dada ayam ukuran sekali suap, bumbui sebentar dengan merica dan sedikit saus tiram.'),
      (v_recipe_id, 2, 'Panaskan minyak, tumis bawang putih cincang hingga harum.'),
      (v_recipe_id, 3, 'Masukkan potongan ayam (dan irisan wortel jika ada), aduk hingga ayam berubah warna.'),
      (v_recipe_id, 4, 'Tuangkan sisa saus tiram, kecap manis, dan sedikit air. Masak hingga ayam matang dan kuah mengental.');

    -- 11. Nasi Gila Anak Kos Simpel
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Nasi Gila Anak Kos Simpel',
      'Topping tumisan sosis, bakso, dan telur bumbu gurih manis yang disiramkan langsung di atas nasi putih panas.',
      NULL, 12, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Sosis Sapi', '2 buah', false),
      ('Bakso Sapi', '3 butir', false),
      ('Telur Ayam', '1 butir', false),
      ('Nasi Putih', '1 piring', false),
      ('Bawang Putih', '2 siung', true),
      ('Bawang Merah', '2 siung', true),
      ('Cabai Rawit', '3 buah', true),
      ('Kecap Manis', '1.5 sdm', true),
      ('Saus Sambal', '1 sdm', true),
      ('Saus Tiram', '1 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Iris sosis dan bakso sapi, cincang bawang putih, bawang merah, dan cabai rawit.'),
      (v_recipe_id, 2, 'Tumis bawang dan cabai hingga harum, masukkan sosis dan bakso lalu aduk hingga berubah warna.'),
      (v_recipe_id, 3, 'Sisihkan tumisan ke pinggir wajan, pecahkan telur lalu orak-arik hingga setengah matang, kemudian campurkan.'),
      (v_recipe_id, 4, 'Masukkan kecap manis, saus sambal, dan saus tiram dengan sedikit air, masak hingga kuah mengental lalu siramkan di atas nasi putih.');

    -- 12. Tumis Tauge Tahu Putih
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tumis Tauge Tahu Putih',
      'Sayuran murah meriah kaya nutrisi dengan tekstur renyah tauge berpadu tahu lembut gurih.',
      NULL, 10, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Tahu Putih', '2 kotak', false),
      ('Tauge', '100 gram', false),
      ('Bawang Putih', '2 siung', false),
      ('Daun Bawang', '1 batang', true),
      ('Saus Tiram', '1 sdm', true),
      ('Garam', '1/4 sdt', true),
      ('Cabai Merah', '1 buah', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong tahu menjadi dadu kecil, goreng hingga berkulit tipis lalu tiriskan; cuci bersih tauge.'),
      (v_recipe_id, 2, 'Tumis bawang putih cincang (dan irisan cabai merah jika ada) hingga harum.'),
      (v_recipe_id, 3, 'Masukkan tahu goreng dan tauge, tambahkan saus tiram, sedikit garam, dan 2 sdm air.'),
      (v_recipe_id, 4, 'Aduk cepat dengan api besar selama 1 menit agar tauge tetap renyah, taburi daun bawang lalu angkat.');

    -- 13. Telur Ceplok Balado Cepat (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Telur Ceplok Balado Cepat',
      'Menu hemat kos favorit dengan siraman bumbu balado pedas manis yang meresap ke dalam telur goreng.',
      NULL, 15, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Telur Ayam', '2 butir', false),
      ('Cabai Merah', '3 buah', false),
      ('Bawang Merah', '3 siung', true),
      ('Bawang Putih', '1 siung', true),
      ('Tomat', '1/2 buah', true),
      ('Garam', '1/4 sdt', true),
      ('Gula Pasir', '1/2 sdt', true),
      ('Minyak Goreng', '3 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Goreng telur mata sapi (ceplok) hingga pinggirannya kecokelatan, angkat dan tiriskan.'),
      (v_recipe_id, 2, 'Iris tipis atau ulek kasar cabai merah, bawang merah, bawang putih, dan tomat.'),
      (v_recipe_id, 3, 'Tumis bumbu halus dengan sedikit minyak hingga matang harum dan tidak langu, beri garam dan gula pasir.'),
      (v_recipe_id, 4, 'Masukkan telur ceplok ke dalam bumbu, aduk perlahan agar bumbu melumuri telur secara merata, lalu angkat.');

    -- 14. Kornet Tumis Bawang Cabai (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Kornet Tumis Bawang Cabai',
      'Olahan kornet kaleng yang gurih dan sedap beraroma bawang melimpah, penyelamat praktis saat malas masak rumit.',
      NULL, 8, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Kornet Sapi', '100 gram', false),
      ('Bawang Merah', '3 siung', false),
      ('Cabai Rawit', '3 buah', true),
      ('Bawang Putih', '1 siung', true),
      ('Telur Ayam', '1 butir', true),
      ('Minyak Goreng', '1 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Iris tipis bawang merah, bawang putih, dan cabai rawit.'),
      (v_recipe_id, 2, 'Panaskan 1 sdm minyak, tumis irisan bawang dan cabai hingga layu dan harum.'),
      (v_recipe_id, 3, 'Masukkan kornet sapi, tekan-tekan dengan spatula agar terurai dan masak dengan api sedang hingga warnanya menggelap gurih.'),
      (v_recipe_id, 4, '(Opsional) Masukkan kocokan telur lalu aduk orak-arik bersama kornet hingga matang, sajikan bersama nasi hangat.');

    -- 15. Kentang Goreng Balur Telur Gurih (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Kentang Goreng Balur Telur Gurih',
      'Camilan mengenyangkan sekaligus lauk hemat berbahan dasar kentang empuk yang dibalut gurihnya telur.',
      NULL, 15, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Kentang', '1 buah', false),
      ('Telur Ayam', '1 butir', false),
      ('Garam', '1/2 sdt', true),
      ('Merica Bubuk', '1/4 sdt', true),
      ('Daun Bawang', '1 batang', true),
      ('Minyak Goreng', 'secukupnya', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Kupas kentang, potong bentuk dadu atau stik memanjang, lalu rebus atau kukus hingga setengah empuk (sekitar 5 menit).'),
      (v_recipe_id, 2, 'Kocok telur dalam mangkuk bersama garam, merica, dan irisan daun bawang.'),
      (v_recipe_id, 3, 'Celupkan potongan kentang ke dalam kocokan telur hingga terbalur rata.'),
      (v_recipe_id, 4, 'Goreng kentang di minyak panas hingga permukaan telur keemasan dan renyah, angkat dan tiriskan.');

    -- 16. Teri Krispi Sambal Bawang (Hemat Kos: 2 bahan utama)
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Teri Krispi Sambal Bawang',
      'Lauk kering awet rasa asin pedas nampol dari ikan teri goreng renyah dan irisan bawang cabai.',
      NULL, 12, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Ikan Teri', '50 gram', false),
      ('Cabai Rawit', '5 buah', false),
      ('Bawang Merah', '4 siung', true),
      ('Bawang Putih', '2 siung', true),
      ('Gula Pasir', '1/4 sdt', true),
      ('Minyak Goreng', 'secukupnya', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Cuci bersih ikan teri dengan air hangat untuk mengurangi keasinan berlebih, lalu tiriskan sampai kering.'),
      (v_recipe_id, 2, 'Goreng ikan teri dalam minyak panas dengan api sedang hingga kering dan renyah, lalu angkat dan tiriskan.'),
      (v_recipe_id, 3, 'Iris kasar bawang merah, bawang putih, dan cabai rawit, lalu tumis hingga harum layu dan matang.'),
      (v_recipe_id, 4, 'Matikan api kompor, masukkan ikan teri goreng dan sedikit gula, aduk cepat hingga tercampur rata agar teri tetap garing.');

  END IF;
END $$;
