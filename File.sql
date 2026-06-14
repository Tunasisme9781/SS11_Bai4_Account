create schema taikhoan;
create table taikhoan.accounts (
                                   account_id serial primary key ,
                                   customer_name varchar(100) not null ,
                                   balance numeric(12,2) not null
);
create table taikhoan.transactions(
                                      trans_id serial primary key ,
                                      account_id int references taikhoan.accounts(account_id),
                                      amount numeric(12,2) not null ,
                                      trans_type varchar(20) not null ,
                                      created_at timestamp default now()
);


INSERT INTO taikhoan.accounts(customer_name, balance)
VALUES
    ('Nguyen Van A',1000000),
    ('Tran Thi B',2000000),
    ('Le Van C',500000),
    ('Pham Thi D',3000000),
    ('Hoang Van E',1500000),
    ('Vo Thi F',800000),
    ('Nguyen Van G',10000000),
    ('Tran Van H',250000),
    ('Le Thi I',750000),
    ('Pham Van K',5000000);

INSERT INTO taikhoan.transactions(account_id, amount, trans_type)
VALUES
    (1,100000,'DEPOSIT'),
    (2,500000,'DEPOSIT'),
    (3,200000,'WITHDRAW'),
    (4,1000000,'DEPOSIT'),
    (5,300000,'WITHDRAW'),
    (6,400000,'DEPOSIT'),
    (7,2000000,'WITHDRAW'),
    (8,100000,'DEPOSIT'),
    (9,250000,'WITHDRAW'),
    (10,500000,'DEPOSIT');

-- TRANSACTION RÚT TIỀN THÀNH CÔNG
-- account_id = 2
-- rút 300000

BEGIN;

DO $$
    DECLARE
        v_balance NUMERIC(12,2);
        v_amount NUMERIC(12,2) := 300000;
    BEGIN

        SELECT balance
        INTO v_balance
        FROM taikhoan.accounts
        WHERE account_id = 2;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Khong tim thay tai khoan';
        END IF;

        IF v_balance < v_amount THEN
            RAISE EXCEPTION 'Khong du so du';
        END IF;

        UPDATE taikhoan.accounts
        SET balance = balance - v_amount
        WHERE account_id = 2;

        INSERT INTO taikhoan.transactions(
            account_id,
            amount,
            trans_type
        )
        VALUES(
                  2,
                  v_amount,
                  'WITHDRAW'
              );

    END $$;

COMMIT;

-- KIỂM TRA KẾT QUẢ

SELECT *
FROM taikhoan.accounts
WHERE account_id = 2;

SELECT *
FROM taikhoan.transactions
ORDER BY trans_id DESC;



-- MÔ PHỎNG LỖI
-- account_id = 999 không tồn tại


BEGIN;

DO $$
    DECLARE
        v_balance NUMERIC(12,2);
        v_amount NUMERIC(12,2) := 300000;
    BEGIN

        SELECT balance
        INTO v_balance
        FROM taikhoan.accounts
        WHERE account_id = 2;

        IF v_balance < v_amount THEN
            RAISE EXCEPTION 'Khong du so du';
        END IF;

        UPDATE taikhoan.accounts
        SET balance = balance - v_amount
        WHERE account_id = 2;

        INSERT INTO taikhoan.transactions(
            account_id,
            amount,
            trans_type
        )
        VALUES(
                  999,
                  v_amount,
                  'WITHDRAW'
              );

    END $$;

COMMIT;



-- CHỨNG MINH ROLLBACK
-- balance vẫn giữ nguyên


SELECT *
FROM taikhoan.accounts
WHERE account_id = 2;

SELECT *
FROM taikhoan.transactions
ORDER BY trans_id DESC;



-- KIỂM TRA TÍNH TOÀN VẸN


SELECT
    a.account_id,
    a.customer_name,
    a.balance,
    COUNT(t.trans_id) AS total_transactions
FROM taikhoan.accounts a
         LEFT JOIN taikhoan.transactions t
                   ON a.account_id = t.account_id
GROUP BY
    a.account_id,
    a.customer_name,
    a.balance
ORDER BY a.account_id;
