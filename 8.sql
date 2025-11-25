-- 1. Tạo bảng accounts
CREATE TABLE IF NOT EXISTS accounts (
    account_id SERIAL PRIMARY KEY,
    account_name VARCHAR(50) NOT NULL,
    balance NUMERIC(12,2) NOT NULL
);

-- 2. Chèn dữ liệu mẫu
INSERT INTO accounts (account_name, balance) VALUES
('A', 1000.00),
('B', 500.00);

-- 3. Session A: Đọc giá trị tài khoản → Session B thay đổi giá trị → Session A đọc lại
-- a. Session A - Lần 1: Đọc giá trị
BEGIN;
SELECT balance FROM accounts WHERE account_id = 1;
-- Kết quả: 1000.00

-- b. Session B: Cập nhật và commit
-- (Thực hiện trong session khác)
BEGIN;
UPDATE accounts SET balance = 800.00 WHERE account_id = 1;
COMMIT;

-- c. Session A - Lần 2: Đọc lại giá trị
SELECT balance FROM accounts WHERE account_id = 1;
-- Kết quả: 800.00 (tùy vào isolation level)

-- 4. Thử với isolation levels khác nhau
-- a. READ COMMITTED
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Session A (READ COMMITTED)
BEGIN;
SELECT balance FROM accounts WHERE account_id = 1; -- 1000.00
-- Chờ Session B thực hiện update và commit
SELECT balance FROM accounts WHERE account_id = 1; -- 800.00 (đã thấy thay đổi)
COMMIT;

-- b. REPEATABLE READ
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- Session A (REPEATABLE READ)
BEGIN;
SELECT balance FROM accounts WHERE account_id = 1; -- 1000.00
-- Chờ Session B thực hiện update và commit
SELECT balance FROM accounts WHERE account_id = 1; -- 1000.00 (không thấy thay đổi)
COMMIT;

-- 5. Ghi nhận kết quả và tránh Non-Repeatable Read
-- - Non-Repeatable Read xảy ra khi:
--   + Một transaction đọc cùng dữ liệu nhiều lần.
--   + Giao dịch khác thay đổi dữ liệu giữa hai lần đọc.
-- - REPEATABLE READ tránh được hiện tượng này bằng cách khóa dữ liệu.
