-- 1. Tạo schema bai5
CREATE SCHEMA IF NOT EXISTS bai5;

-- 2. Tạo bảng employees theo đúng mô tả
CREATE TABLE bai5.employees (
                                id SERIAL PRIMARY KEY,
                                name VARCHAR(100) NOT NULL,
                                department VARCHAR(50),
                                salary NUMERIC(10,2),
                                bonus NUMERIC(10,2) DEFAULT 0
);

-- 3. Thêm dữ liệu mẫu
INSERT INTO bai5.employees (name, department, salary) VALUES
                                                          ('Nguyen Van A', 'HR', 4000),
                                                          ('Tran Thi B', 'IT', 6000),
                                                          ('Le Van C', 'Finance', 10500),
                                                          ('Pham Thi D', 'IT', 8000),

CREATE OR REPLACE PROCEDURE bai5.update_employee_status(
    p_emp_id INT,        -- Tham số IN: Mã nhân viên
    OUT p_status TEXT    -- Tham số OUT: Trạng thái sau khi cập nhật
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_salary NUMERIC(10,2); -- Biến trung gian để lưu lương hiện tại
BEGIN
    -- Mục tiêu 2 & 4: Lấy lương lưu vào biến trung gian và xử lý lỗi không tìm thấy
    SELECT salary INTO v_salary
    FROM bai5.employees
    WHERE id = p_emp_id;

    -- Kích hoạt lỗi nếu câu lệnh SELECT ở trên không quét được dòng nào (NOT FOUND)
    IF NOT FOUND THEN
        RAISE EXCEPTION '❌ Lỗi: Không tìm thấy nhân viên nào có ID = %', p_emp_id;
    END IF;

    -- Mục tiêu 3: Sử dụng cấu trúc điều kiện (IF/ELSIF) để xét thưởng và trả trạng thái
    IF v_salary < 5000 THEN
        UPDATE bai5.employees SET bonus = 500 WHERE id = p_emp_id;
        p_status := 'Nhân viên lương cơ bản (Đã thưởng 500)';

    ELSIF v_salary <= 10000 THEN
        UPDATE bai5.employees SET bonus = 1000 WHERE id = p_emp_id;
        p_status := 'Nhân viên lương khá (Đã thưởng 1,000)';

    ELSE
        UPDATE bai5.employees SET bonus = 2000 WHERE id = p_emp_id;
        p_status := 'Nhân viên lương cao (Đã thưởng 2,000)';
    END IF;

END;
$$;

CREATE OR REPLACE PROCEDURE bai5.update_employee_status(
    p_emp_id INT,
    OUT p_status TEXT
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_salary NUMERIC(10,2);
BEGIN
    -- Bước 1: Lấy mức lương của nhân viên theo ID
    SELECT salary INTO v_salary
    FROM bai5.employees
    WHERE id = p_emp_id;

    -- Bước 2: Bắt lỗi nếu không tìm thấy nhân viên
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Employee not found';
    END IF;

    -- Bước 3: Phân loại trạng thái (status) dựa trên mức lương
    IF v_salary < 5000 THEN
        p_status := 'Junior';

    ELSIF v_salary >= 5000 AND v_salary <= 10000 THEN
        p_status := 'Mid-level';

    ELSE -- Trường hợp còn lại là lương > 10000
        p_status := 'Senior';
    END IF;

    -- 💡 LƯU Ý THÊM:
    -- Vì bảng employees hiện tại (theo hình ảnh) không có cột "status",
    -- nên lệnh dưới đây được viết dưới dạng comment.
    -- Nếu đề bài yêu cầu cập nhật thẳng vào database, bạn cần ALTER TABLE thêm cột status trước,
    -- sau đó bỏ dấu "--" ở dòng UPDATE dưới đây đi nhé:

    -- UPDATE bai5.employees SET status = p_status WHERE id = p_emp_id;

END;
$$;

DO $$
    DECLARE
        v_result_status TEXT;
    BEGIN
        -- Thử nghiệm với ID = 4 (Phạm Thị D, lương 8000 -> Dự kiến: Mid-level)
        CALL bai5.update_employee_status(4, v_result_status);
        RAISE NOTICE '✅ Trạng thái của nhân viên ID 4 là: %', v_result_status;

        -- Thử nghiệm với ID = 5 (Đỗ Văn E, lương 12000 -> Dự kiến: Senior)
        CALL bai5.update_employee_status(5, v_result_status);
        RAISE NOTICE '✅ Trạng thái của nhân viên ID 5 là: %', v_result_status;
    END;
$$;