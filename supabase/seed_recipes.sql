-- =============================================================================
-- SnapRecipe Seed Data (16 Resep Sederhana & Praktis)
-- Target: Supabase PostgreSQL
-- Skrip ini idempotent: aman dijalankan di Supabase SQL Editor kapan saja.
-- =============================================================================

-- 1. Pastikan seluruh Master Bahan Makanan tersedia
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

-- 2. Memasukkan 16 Resep, Bahan, dan Langkah Memasak
DO $$
DECLARE
  v_recipe_id uuid;
BEGIN

  -- ---------------------------------------------------------------------------
  -- 1. Telur Dadar Krispi Anak Kos (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Telur Dadar Krispi Anak Kos') THEN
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
      ('Cabai Rawit', '2 buah', true),
      ('Minyak Goreng', '3 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Pecahkan telur ke dalam mangkuk, tambahkan garam (serta irisan daun bawang & cabai jika ada).'),
      (v_recipe_id, 2, 'Kocok lepas telur hingga berbusa agar hasil dadaran lebih mengembang dan renyah.'),
      (v_recipe_id, 3, 'Panaskan minyak goreng secukupnya di wajan dengan api sedang-besar hingga benar-benar panas.'),
      (v_recipe_id, 4, 'Tuang kocokan telur dari posisi agak tinggi, goreng hingga kedua sisi kecokelatan dan pinggirannya garing berenda.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 2. Nasi Goreng Kecap Hemat (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Nasi Goreng Kecap Hemat') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Nasi Goreng Kecap Hemat',
      'Nasi goreng kilat memanfaatkan nasi sisa semalam dan kecap manis, praktis tanpa bumbu ulek.',
      NULL, 12, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Nasi Putih', '1 piring', false),
      ('Kecap Manis', '2 sdm', false),
      ('Telur Ayam', '1 butir', true),
      ('Bawang Putih', '2 siung', true),
      ('Sosis Sapi', '1 buah', true),
      ('Garam', 'sejumput', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Siapkan nasi putih dingin (sebaiknya dari kulkas), urai gumpalannya agar butirannya tidak menempel saat digoreng.'),
      (v_recipe_id, 2, 'Panaskan sedikit minyak, tumis bawang putih cincang dan buat telur orak-arik (jika ada bahan tambahan).'),
      (v_recipe_id, 3, 'Masukkan nasi putih, tuangkan kecap manis dan sejumput garam, lalu aduk cepat dengan api besar.'),
      (v_recipe_id, 4, 'Masak hingga bumbu kecap meresap rata dan nasi beraroma harum agak berasap, sajikan hangat.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 3. Tempe Orek Kecap Simpel (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Tempe Orek Kecap Simpel') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tempe Orek Kecap Simpel',
      'Lauk tahan lama favorit anak kos dan keluarga, manis gurih dan sangat cocok disantap bersama nasi hangat.',
      NULL, 15, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Tempe', '1/2 papan', false),
      ('Kecap Manis', '2 sdm', false),
      ('Bawang Merah', '3 siung', true),
      ('Bawang Putih', '2 siung', true),
      ('Cabai Merah', '2 buah', true),
      ('Garam', '1/4 sdt', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong tempe berbentuk dadu kecil atau korek api, goreng setengah kering lalu tiriskan.'),
      (v_recipe_id, 2, 'Tumis irisan bawang merah, bawang putih, dan cabai merah hingga layu dan wangi.'),
      (v_recipe_id, 3, 'Masukkan tempe goreng, tuangkan kecap manis, sedikit garam, dan 3 sdm air.'),
      (v_recipe_id, 4, 'Aduk rata hingga bumbu meresap kecokelatan dan kuah menyusut kering, lalu angkat.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 4. Roti Panggang Telur Praktis (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Roti Panggang Telur Praktis') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Roti Panggang Telur Praktis',
      'Sarapan cepat 8 menit sebelum kuliah atau berangkat kerja dengan bahan minimalis.',
      NULL, 8, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Roti Tawar', '2 lembar', false),
      ('Telur Ayam', '1 butir', false),
      ('Mentega / Margarin', '1 sdm', true),
      ('Saus Sambal', '1 sdm', true),
      ('Garam', 'sejumput', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Olesi roti tawar dengan margarin tipis-tipis di kedua sisi.'),
      (v_recipe_id, 2, 'Panggang roti di atas teflon dengan api kecil hingga kedua sisi kecokelatan dan renyah, lalu sisihkan.'),
      (v_recipe_id, 3, 'Pada teflon yang sama, goreng telur mata sapi atau orak-arik dengan sedikit mentega dan taburan garam.'),
      (v_recipe_id, 4, 'Letakkan telur di antara lembaran roti, tambahkan saus sambal sesuai selera, dan potong segitiga.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 5. Tumis Kangkung Bawang Putih
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Tumis Kangkung Bawang Putih') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tumis Kangkung Bawang Putih',
      'Sayuran hijau segar bertekstur renyah dengan aroma bawang putih dan saus tiram gurih.',
      NULL, 10, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Kangkung', '1 ikat', false),
      ('Bawang Putih', '3 siung', false),
      ('Saus Tiram', '1 sdm', false),
      ('Cabai Rawit', '3 buah', true),
      ('Garam', '1/4 sdt', true),
      ('Minyak Goreng', '2 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Petik daun dan batang muda kangkung, cuci bersih di air mengalir lalu tiriskan.'),
      (v_recipe_id, 2, 'Tumis bawang putih cincang dan irisan cabai rawit dengan api sedang hingga harum kekuningan.'),
      (v_recipe_id, 3, 'Besarkan api ke tingkat maksimal, masukkan kangkung lalu tuang saus tiram dan 2 sdm air.'),
      (v_recipe_id, 4, 'Aduk cepat selama 1-2 menit agar kangkung tetap berwarna hijau segar dan renyah, segera matikan api.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 6. Mie Tek-Tek Kuah Hangat
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Mie Tek-Tek Kuah Hangat') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Mie Tek-Tek Kuah Hangat',
      'Olahan mie instan naik kelas dengan kuah kental, telur lembut, dan sayuran segar penangkal lapar malam hari.',
      NULL, 12, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Mie Instan', '1 bungkus', false),
      ('Telur Ayam', '1 butir', false),
      ('Sawi Hijau', '3 lembar', false),
      ('Bawang Putih', '2 siung', true),
      ('Cabai Rawit', '2 buah', true),
      ('Tomat', '1/2 buah', true),
      ('Saus Sambal', '1 sdm', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Cincang bawang putih dan iris cabai rawit, tumis sebentar di panci dengan 1 sdt minyak hingga wangi.'),
      (v_recipe_id, 2, 'Tuangkan 350 ml air ke dalam panci, lalu didihkan.'),
      (v_recipe_id, 3, 'Masukkan mie instan beserta bumbunya, lalu pecahkan telur langsung ke dalam kuah tanpa diaduk hancur.'),
      (v_recipe_id, 4, 'Masukkan potongan sawi hijau dan irisan tomat di menit terakhir, masak hingga mie kenyal lalu sajikan hangat.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 7. Orak-Arik Telur Sosis
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Orak-Arik Telur Sosis') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Orak-Arik Telur Sosis',
      'Kombinasi protein praktis yang gurih dan disukai semua umur, cocok untuk lauk sarapan maupun bekal.',
      NULL, 10, 1, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Telur Ayam', '2 butir', false),
      ('Sosis Sapi', '2 buah', false),
      ('Bawang Putih', '2 siung', false),
      ('Saus Sambal', '1 sdm', true),
      ('Daun Bawang', '1 batang', true),
      ('Merica Bubuk', 'sejumput', true),
      ('Garam', '1/4 sdt', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Iris sosis serong tipis dan cincang halus bawang putih.'),
      (v_recipe_id, 2, 'Tumis bawang putih dengan sedikit minyak hingga harum, lalu masukkan irisan sosis hingga sedikit mekar.'),
      (v_recipe_id, 3, 'Tuang kocokan telur yang sudah dibumbui sedikit garam dan merica ke dalam wajan.'),
      (v_recipe_id, 4, 'Aduk perlahan hingga telur berbutir matang lembut, taburi irisan daun bawang, lalu angkat.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 8. Tahu Goreng Saus Kecap Pedas (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Tahu Goreng Saus Kecap Pedas') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Tahu Goreng Saus Kecap Pedas',
      'Tahu goreng hangat berkulit renyah disiram racikan kecap manis pedas cabai rawit.',
      NULL, 15, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Tahu Putih', '4 kotak', false),
      ('Kecap Manis', '2 sdm', false),
      ('Cabai Rawit', '4 buah', true),
      ('Bawang Merah', '3 siung', true),
      ('Daun Bawang', '1 batang', true),
      ('Garam', '1/2 sdt', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong tahu berbentuk dadu sedang, rendam sebentar dalam air garam, lalu goreng dalam minyak panas hingga berkulit renyah.'),
      (v_recipe_id, 2, 'Iris tipis cabai rawit, bawang merah, dan daun bawang.'),
      (v_recipe_id, 3, 'Campurkan irisan bumbu bersama kecap manis dan 1 sdm air hangat di mangkuk kecil, aduk rata.'),
      (v_recipe_id, 4, 'Letakkan tahu goreng di piring, siram dengan saus kecap pedas selagi hangat.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 9. Sayur Bening Bayam Wortel
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Sayur Bening Bayam Wortel') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Sayur Bening Bayam Wortel',
      'Masakan rumahan berkuah bening segar tanpa minyak, kaya serat dan menyehatkan tubuh.',
      NULL, 15, 2, 'mudah'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Bayam', '1 ikat', false),
      ('Wortel', '1 buah', false),
      ('Bawang Merah', '3 siung', false),
      ('Garam', '1/2 sdt', false),
      ('Gula Pasir', '1/2 sdt', true),
      ('Tomat', '1/2 buah', true),
      ('Bawang Putih', '1 siung', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Cuci bersih daun bayam, kupas wortel lalu potong bulat tipis, dan iris tipis bawang merah.'),
      (v_recipe_id, 2, 'Didihkan 600 ml air di panci, lalu masukkan irisan bawang merah dan potongan wortel hingga wortel empuk.'),
      (v_recipe_id, 3, 'Masukkan garam dan gula pasir, aduk hingga larut dan cicipi rasanya.'),
      (v_recipe_id, 4, 'Masukkan daun bayam dan potongan tomat, masak singkat sekitar 1-2 menit agar tetap segar, lalu matikan api.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 10. Ayam Tumis Saus Tiram
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Ayam Tumis Saus Tiram') THEN
    INSERT INTO public.recipes (title, description, image_url, cook_time_minutes, servings, difficulty)
    VALUES (
      'Ayam Tumis Saus Tiram',
      'Potongan dada ayam empuk berbalut saus tiram kental gurih manis dengan bahan seadanya.',
      NULL, 20, 2, 'sedang'
    ) RETURNING id INTO v_recipe_id;

    INSERT INTO public.recipe_ingredients (recipe_id, ingredient_id, quantity_text, is_optional)
    SELECT v_recipe_id, id, qty, opt FROM (VALUES
      ('Dada Ayam', '200 gram', false),
      ('Saus Tiram', '2 sdm', false),
      ('Bawang Putih', '3 siung', false),
      ('Kecap Manis', '1 sdm', true),
      ('Merica Bubuk', '1/4 sdt', true),
      ('Wortel', '1/2 buah', true),
      ('Daun Bawang', '1 batang', true)
    ) AS t(name, qty, opt)
    JOIN public.ingredients i ON i.name = t.name;

    INSERT INTO public.recipe_steps (recipe_id, step_number, instruction) VALUES
      (v_recipe_id, 1, 'Potong dada ayam bentuk dadu atau memanjang, bumbui dengan sedikit merica dan 1/2 sdm saus tiram.'),
      (v_recipe_id, 2, 'Panaskan 2 sdm minyak di wajan, tumis bawang putih cincang hingga harum kekuningan.'),
      (v_recipe_id, 3, 'Masukkan potongan ayam (dan irisan wortel bila ada), tumis dan aduk hingga ayam berubah warna keputihan.'),
      (v_recipe_id, 4, 'Tambahkan sisa saus tiram, kecap manis, dan 50 ml air, masak dengan api sedang hingga saus meresap kental dan ayam matang.');
  END IF;

  -- ---------------------------------------------------------------------------
  -- 11. Nasi Gila Anak Kos Simpel
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Nasi Gila Anak Kos Simpel') THEN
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
  END IF;

  -- ---------------------------------------------------------------------------
  -- 12. Tumis Tauge Tahu Putih
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Tumis Tauge Tahu Putih') THEN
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
  END IF;

  -- ---------------------------------------------------------------------------
  -- 13. Telur Ceplok Balado Cepat (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Telur Ceplok Balado Cepat') THEN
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
  END IF;

  -- ---------------------------------------------------------------------------
  -- 14. Kornet Tumis Bawang Cabai (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Kornet Tumis Bawang Cabai') THEN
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
  END IF;

  -- ---------------------------------------------------------------------------
  -- 15. Kentang Goreng Balur Telur Gurih (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Kentang Goreng Balur Telur Gurih') THEN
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
  END IF;

  -- ---------------------------------------------------------------------------
  -- 16. Teri Krispi Sambal Bawang (Mode Hemat Kos: 2 Bahan Utama)
  -- ---------------------------------------------------------------------------
  IF NOT EXISTS (SELECT 1 FROM public.recipes WHERE title = 'Teri Krispi Sambal Bawang') THEN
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
