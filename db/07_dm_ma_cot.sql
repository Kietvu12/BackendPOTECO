-- =====================================================================
-- POTECO - Mã cột gợi ý
-- Danh sách hiện dưới ô Mã cột trên ứng dụng. Quản trị thêm, sửa, tắt trên web.
-- Mã không có khoảng trắng vì tên cột được ghép "mã + STT".
-- =====================================================================

BEGIN;

CREATE TABLE IF NOT EXISTS dm_ma_cot (
    ma          varchar(30) PRIMARY KEY CHECK (ma !~ '\s'),
    ten         varchar(150),
    thu_tu      smallint    NOT NULL DEFAULT 0,
    hoat_dong   boolean     NOT NULL DEFAULT true,
    ghi_chu     text
);

COMMENT ON TABLE dm_ma_cot IS 'Ma cot goi y khi bam o Ma cot. Khong xoa cung, chi tat.';

INSERT INTO dm_ma_cot (ma, ten, thu_tu) VALUES
    ('VT', 'Cột viễn thông', 1),
    ('ĐL', 'Cột điện lực', 2)
ON CONFLICT (ma) DO NOTHING;

COMMIT;
