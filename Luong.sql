-- Tạo bảng nhân viên
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    emp_name VARCHAR(100),
    job_level INT,
    salary NUMERIC
);
-- Chèn dữ liệu mẫu đại diện cho 3 cấp bậc (level)
INSERT INTO employees (emp_name, job_level, salary) VALUES
('Nguyen Van A', 1, 10000000), -- Level 1
('Tran Thi B', 2, 15000000), -- Level 2
('Le Van C', 3, 20000000); -- Level 3

-- Tạo Procedure điều chỉnh lương
CREATE OR REPLACE PROCEDURE adjust_salary(
    p_emp_id INT,               -- Tham số đầu vào: ID nhân viên
    OUT p_new_salary NUMERIC    -- Tham số đầu ra: Lương sau khi cập nhật
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_job_level INT;
    v_current_salary NUMERIC;
BEGIN
    -- Lấy thông tin job_level và salary hiện tại của nhân viên
    SELECT job_level, salary INTO v_job_level, v_current_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    -- Kiểm tra điều kiện để tính lương mới dựa trên job_level
    IF v_job_level = 1 THEN
        p_new_salary := v_current_salary * 1.05; -- Tăng 5%
    ELSIF v_job_level = 2 THEN
        p_new_salary := v_current_salary * 1.10; -- Tăng 10%
    ELSIF v_job_level = 3 THEN
        p_new_salary := v_current_salary * 1.15; -- Tăng 15%
    ELSE
        p_new_salary := v_current_salary;        -- Không đổi nếu level khác
    END IF;

    -- Cập nhật mức lương mới vào bảng employees
    UPDATE employees
    SET salary = p_new_salary
    WHERE emp_id = p_emp_id;
END;
$$;

-- Thực thi thử cập nhật lương cho nhân viên có emp_id = 3
DO $$
DECLARE
    v_new_salary NUMERIC; -- Biến tạm để hứng kết quả trả về
BEGIN
    -- Gọi Procedure, truyền tham số ID và biến hứng
    CALL adjust_salary(3, v_new_salary);
    
    -- In kết quả ra tab Messages
    RAISE NOTICE 'Mức lương mới của nhân viên có ID 3 là: %', v_new_salary;
END;
$$;

-- Kiểm tra lại trong bảng xem dữ liệu đã được cập nhật chưa
SELECT * FROM employees WHERE emp_id = 3;