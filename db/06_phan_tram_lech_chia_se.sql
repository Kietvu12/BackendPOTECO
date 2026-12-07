-- =====================================================================
-- POTECO - % lệch chiều dài tuyến khi chia sẻ file
-- Mặc định 3%. Chiều dài báo cáo = chiều dài tọa độ × (1 + % / 100).
-- Cột lệch Bắc/Nam/Đông/Tây không còn dùng; giữ lại để không mất dữ liệu cũ.
-- =====================================================================

BEGIN;

ALTER TABLE tuyen
  ADD COLUMN IF NOT EXISTS phan_tram_lech numeric(6,2) NOT NULL DEFAULT 3;

ALTER TABLE tuyen_phien_ban
  ADD COLUMN IF NOT EXISTS phan_tram_lech numeric(6,2) NOT NULL DEFAULT 3;

UPDATE tuyen SET phan_tram_lech = 3 WHERE phan_tram_lech IS NULL;
UPDATE tuyen_phien_ban SET phan_tram_lech = 3 WHERE phan_tram_lech IS NULL;

ALTER TABLE tuyen DROP CONSTRAINT IF EXISTS tuyen_phan_tram_lech_check;
ALTER TABLE tuyen
  ADD CONSTRAINT tuyen_phan_tram_lech_check
  CHECK (phan_tram_lech >= 0 AND phan_tram_lech <= 100);

ALTER TABLE tuyen_phien_ban DROP CONSTRAINT IF EXISTS tuyen_phien_ban_phan_tram_lech_check;
ALTER TABLE tuyen_phien_ban
  ADD CONSTRAINT tuyen_phien_ban_phan_tram_lech_check
  CHECK (phan_tram_lech >= 0 AND phan_tram_lech <= 100);

COMMENT ON COLUMN tuyen.phan_tram_lech IS
  '% lệch kéo dài chiều dài tuyến. Mặc định 3. Chỉ nhập khi chia sẻ file.';
COMMENT ON COLUMN tuyen_phien_ban.phan_tram_lech IS
  '% lệch chiều dài tại thời điểm lưu phiên bản. Mặc định 3.';

CREATE OR REPLACE FUNCTION fn_tinh_lai_tuyen(p_tuyen_id uuid)
RETURNS void
LANGUAGE plpgsql AS $$
DECLARE
    v_so_cot  integer;
    v_chieu_dai numeric(12,2);
    v_n       numeric(6,3);
BEGIN
    SELECT count(*) INTO v_so_cot
      FROM cot WHERE tuyen_id = p_tuyen_id AND xoa_luc IS NULL;

    SELECT round(fn_chieu_dai_tuyen_m(p_tuyen_id) * (1 + coalesce(t.phan_tram_lech, 3) / 100.0), 2)
      INTO v_chieu_dai
      FROM tuyen t WHERE t.id = p_tuyen_id;

    SELECT l.he_so_n INTO v_n
      FROM tuyen t JOIN dm_loai_cong_trinh l ON l.id = t.loai_cong_trinh_id
     WHERE t.id = p_tuyen_id;

    UPDATE tuyen
       SET so_cot            = v_so_cot,
           chieu_dai_tuyen_m = v_chieu_dai,
           he_so_n           = v_n,
           chieu_dai_cap_m   = CASE WHEN v_n IS NULL THEN NULL
                                    ELSE round(v_chieu_dai * v_n, 2) END
     WHERE id = p_tuyen_id;
END;
$$;

COMMENT ON FUNCTION fn_tinh_lai_tuyen(uuid) IS
  'Tinh lai so_cot, chieu_dai_tuyen_m (da cong % lech, mac dinh 3), he_so_n, chieu_dai_cap_m.';

UPDATE dm_loai_cot SET thu_tu = CASE ma
    WHEN 'dl_v' THEN 10
    WHEN 'dl_2v' THEN 11
    WHEN 'dl_lt' THEN 12
    WHEN 'dl_2lt' THEN 13
    WHEN 'lt_cs' THEN 14
    WHEN '2lt_cs' THEN 15
    WHEN 'v_cs' THEN 16
    WHEN '2v_cs' THEN 17
    WHEN 's_cs' THEN 18
    WHEN 'vt_lt' THEN 19
    WHEN 'vt_v' THEN 20
    WHEN 'b_v_cn' THEN 21
    WHEN 'v_cs_cn' THEN 22
    WHEN 'lt_cs_cn' THEN 23
    WHEN 'b_lt_cn' THEN 24
    WHEN 'b_2v_cn' THEN 25
    WHEN '2v_cs_cn' THEN 26
    WHEN '2lt_cs_cn' THEN 27
    WHEN 'b_2lt_cn' THEN 28
    ELSE thu_tu
END
WHERE hien_trang = 'cs';

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT id FROM tuyen WHERE xoa_luc IS NULL LOOP
    PERFORM fn_tinh_lai_tuyen(r.id);
  END LOOP;
END $$;

COMMIT;
