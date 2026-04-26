-- ============================================================
--  EXPENSE TRACKER - Complete MySQL Schema
--  Includes: Tables, Views, Stored Procedures, Triggers, Indexes
-- ============================================================

CREATE DATABASE IF NOT EXISTS expense_tracker;
USE expense_tracker;

-- ============================================================
-- CORE TABLES
-- ============================================================

CREATE TABLE users (
    user_id     INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100)        NOT NULL,
    email       VARCHAR(150)        NOT NULL UNIQUE,
    created_at  TIMESTAMP           DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80)  NOT NULL UNIQUE,
    icon          VARCHAR(20)  DEFAULT '📦',
    color         VARCHAR(10)  DEFAULT '#888888'
);

CREATE TABLE accounts (
    account_id    INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT             NOT NULL,
    account_name  VARCHAR(100)    NOT NULL,
    account_type  ENUM('wallet','bank','credit','savings') NOT NULL DEFAULT 'bank',
    balance       DECIMAL(12, 2)  NOT NULL DEFAULT 0.00,
    currency      CHAR(3)         NOT NULL DEFAULT 'INR',
    created_at    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE transactions (
    transaction_id  INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT              NOT NULL,
    account_id      INT              NOT NULL,
    category_id     INT              NOT NULL,
    amount          DECIMAL(12, 2)   NOT NULL CHECK (amount > 0),
    type            ENUM('income','expense','transfer') NOT NULL,
    description     VARCHAR(255),
    date            DATE             NOT NULL,
    is_recurring    BOOLEAN          DEFAULT FALSE,
    recur_interval  ENUM('daily','weekly','monthly','yearly') DEFAULT NULL,
    created_at      TIMESTAMP        DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)     REFERENCES users(user_id)         ON DELETE CASCADE,
    FOREIGN KEY (account_id)  REFERENCES accounts(account_id)   ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE budgets (
    budget_id       INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT             NOT NULL,
    category_id     INT             NOT NULL,
    monthly_limit   DECIMAL(12, 2)  NOT NULL CHECK (monthly_limit > 0),
    alert_percent   INT             NOT NULL DEFAULT 80,
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_category (user_id, category_id),
    FOREIGN KEY (user_id)     REFERENCES users(user_id)         ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- ============================================================
-- INDEXES  (performance on common query patterns)
-- ============================================================

CREATE INDEX idx_txn_user_id      ON transactions (user_id);
CREATE INDEX idx_txn_date         ON transactions (date);
CREATE INDEX idx_txn_type         ON transactions (type);
CREATE INDEX idx_txn_category     ON transactions (category_id);
CREATE INDEX idx_txn_account      ON transactions (account_id);
CREATE INDEX idx_txn_user_date    ON transactions (user_id, date);
CREATE INDEX idx_budget_user      ON budgets (user_id);
CREATE INDEX idx_accounts_user    ON accounts (user_id);

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO users (name, email) VALUES
    ('Arjun Kumar',   'arjun@example.com'),
    ('Priya Sharma',  'priya@example.com'),
    ('Ravi Nair',     'ravi@example.com');

INSERT INTO categories (category_name, icon, color) VALUES
    ('Food & Dining',   '🍽️',  '#FF6B6B'),
    ('Transport',       '🚗',  '#4ECDC4'),
    ('Shopping',        '🛒',  '#45B7D1'),
    ('Entertainment',   '🎬',  '#96CEB4'),
    ('Bills & Utilities','💡', '#FFEAA7'),
    ('Health',          '💊',  '#DDA0DD'),
    ('Travel',          '✈️',  '#98D8C8'),
    ('Education',       '📚',  '#F0A500'),
    ('Salary',          '💰',  '#2ECC71'),
    ('Freelance',       '💻',  '#3498DB'),
    ('Groceries',       '🛍️',  '#E67E22'),
    ('Rent',            '🏠',  '#E74C3C');

INSERT INTO accounts (user_id, account_name, account_type, balance, currency) VALUES
    (1, 'HDFC Savings',      'bank',    45000.00, 'INR'),
    (1, 'Paytm Wallet',      'wallet',   3500.00, 'INR'),
    (1, 'ICICI Credit',      'credit',      0.00, 'INR'),
    (2, 'SBI Savings',       'bank',    92000.00, 'INR'),
    (2, 'PhonePe Wallet',    'wallet',   1800.00, 'INR'),
    (3, 'Axis Bank',         'bank',    31000.00, 'INR');

INSERT INTO transactions (user_id, account_id, category_id, amount, type, description, date, is_recurring) VALUES
    -- Arjun (user 1) - April 2025
    (1, 1, 9,  65000.00, 'income',  'April Salary',           '2025-04-01', TRUE),
    (1, 1, 1,    850.00, 'expense', 'Lunch at office canteen','2025-04-02', FALSE),
    (1, 1, 12, 15000.00, 'expense', 'Monthly rent',           '2025-04-03', TRUE),
    (1, 1, 5,   1200.00, 'expense', 'Electricity bill',       '2025-04-05', TRUE),
    (1, 1, 2,    450.00, 'expense', 'Ola cab to airport',     '2025-04-06', FALSE),
    (1, 2, 1,    320.00, 'expense', 'Swiggy dinner',          '2025-04-07', FALSE),
    (1, 1, 3,   3200.00, 'expense', 'Amazon purchase',        '2025-04-09', FALSE),
    (1, 1, 4,    799.00, 'expense', 'Netflix subscription',   '2025-04-10', TRUE),
    (1, 1, 6,    500.00, 'expense', 'Pharmacy',               '2025-04-12', FALSE),
    (1, 1, 11,  2400.00, 'expense', 'Big Bazaar groceries',   '2025-04-14', FALSE),
    (1, 1, 7,  12000.00, 'expense', 'Goa trip booking',       '2025-04-15', FALSE),
    (1, 1, 1,    650.00, 'expense', 'Restaurant dinner',      '2025-04-18', FALSE),
    (1, 1, 2,    280.00, 'expense', 'Metro recharge',         '2025-04-20', FALSE),
    (1, 1, 8,   4500.00, 'expense', 'Online course - React',  '2025-04-22', FALSE),
    (1, 1, 3,   1800.00, 'expense', 'Flipkart - headphones',  '2025-04-25', FALSE),
    (1, 1, 10, 18000.00, 'income',  'Freelance project',      '2025-04-26', FALSE),
    -- March 2025
    (1, 1, 9,  65000.00, 'income',  'March Salary',           '2025-03-01', TRUE),
    (1, 1, 12, 15000.00, 'expense', 'Monthly rent',           '2025-03-03', TRUE),
    (1, 1, 1,   2100.00, 'expense', 'Food & dining',          '2025-03-08', FALSE),
    (1, 1, 5,   1100.00, 'expense', 'Water + electricity',    '2025-03-10', TRUE),
    (1, 1, 3,   5600.00, 'expense', 'Shopping',               '2025-03-15', FALSE),
    (1, 1, 11,  2200.00, 'expense', 'Groceries',              '2025-03-20', FALSE),
    (1, 1, 2,    600.00, 'expense', 'Transport',              '2025-03-22', FALSE),
    (1, 1, 4,    799.00, 'expense', 'Netflix',                '2025-03-25', TRUE),
    -- February 2025
    (1, 1, 9,  65000.00, 'income',  'February Salary',        '2025-02-01', TRUE),
    (1, 1, 12, 15000.00, 'expense', 'Monthly rent',           '2025-02-03', TRUE),
    (1, 1, 1,   1800.00, 'expense', 'Food',                   '2025-02-10', FALSE),
    (1, 1, 5,   1050.00, 'expense', 'Utility bills',          '2025-02-12', TRUE),
    (1, 1, 6,   2200.00, 'expense', 'Medical checkup',        '2025-02-15', FALSE),
    (1, 1, 3,   3100.00, 'expense', 'Shopping',               '2025-02-20', FALSE),
    (1, 1, 11,  2000.00, 'expense', 'Groceries',              '2025-02-25', FALSE),
    -- Priya (user 2) - April 2025
    (2, 4, 9,  75000.00, 'income',  'April Salary',           '2025-04-01', TRUE),
    (2, 4, 1,   1200.00, 'expense', 'Food',                   '2025-04-05', FALSE),
    (2, 4, 12, 18000.00, 'expense', 'Rent',                   '2025-04-03', TRUE),
    (2, 4, 3,   6500.00, 'expense', 'Shopping',               '2025-04-10', FALSE),
    (2, 4, 7,  22000.00, 'expense', 'International flight',   '2025-04-18', FALSE),
    (2, 4, 6,    800.00, 'expense', 'Doctor visit',           '2025-04-22', FALSE);

INSERT INTO budgets (user_id, category_id, monthly_limit, alert_percent) VALUES
    (1, 1,   3000.00, 80),
    (1, 2,   1500.00, 80),
    (1, 3,   5000.00, 80),
    (1, 4,   1000.00, 80),
    (1, 5,   2000.00, 80),
    (1, 6,   1500.00, 80),
    (1, 7,  15000.00, 90),
    (1, 8,   5000.00, 80),
    (1, 11,  3000.00, 80),
    (2, 1,   4000.00, 80),
    (2, 3,   8000.00, 80),
    (2, 7,  20000.00, 90);

-- ============================================================
-- VIEWS
-- ============================================================

-- 1. Monthly spending summary per user
CREATE OR REPLACE VIEW vw_monthly_summary AS
SELECT
    u.name                        AS user_name,
    t.user_id,
    YEAR(t.date)                  AS yr,
    MONTH(t.date)                 AS mo,
    MONTHNAME(t.date)             AS month_name,
    SUM(CASE WHEN t.type = 'expense' THEN t.amount ELSE 0 END) AS total_spent,
    SUM(CASE WHEN t.type = 'income'  THEN t.amount ELSE 0 END) AS total_income,
    SUM(CASE WHEN t.type = 'income'  THEN t.amount ELSE 0 END)
  - SUM(CASE WHEN t.type = 'expense' THEN t.amount ELSE 0 END) AS net_savings,
    COUNT(CASE WHEN t.type = 'expense' THEN 1 END)             AS expense_count
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY t.user_id, u.name, YEAR(t.date), MONTH(t.date), MONTHNAME(t.date);

-- 2. Category spending analysis
CREATE OR REPLACE VIEW vw_category_analysis AS
SELECT
    t.user_id,
    c.category_id,
    c.category_name,
    c.icon,
    SUM(t.amount)                                               AS total_spent,
    COUNT(*)                                                    AS txn_count,
    AVG(t.amount)                                               AS avg_transaction,
    MAX(t.amount)                                               AS max_transaction,
    RANK() OVER (PARTITION BY t.user_id ORDER BY SUM(t.amount) DESC) AS spending_rank
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
WHERE t.type = 'expense'
GROUP BY t.user_id, c.category_id, c.category_name, c.icon;

-- 3. Budget utilization view
CREATE OR REPLACE VIEW vw_budget_status AS
SELECT
    b.user_id,
    u.name                                              AS user_name,
    c.category_name,
    c.icon,
    b.monthly_limit,
    COALESCE(SUM(t.amount), 0)                          AS spent_this_month,
    b.monthly_limit - COALESCE(SUM(t.amount), 0)        AS remaining,
    ROUND(COALESCE(SUM(t.amount), 0) / b.monthly_limit * 100, 1) AS pct_used,
    CASE
        WHEN COALESCE(SUM(t.amount), 0) > b.monthly_limit          THEN 'EXCEEDED'
        WHEN COALESCE(SUM(t.amount), 0) >= b.monthly_limit * b.alert_percent / 100 THEN 'WARNING'
        ELSE 'OK'
    END                                                 AS status
FROM budgets b
JOIN users u      ON b.user_id     = u.user_id
JOIN categories c ON b.category_id = c.category_id
LEFT JOIN transactions t ON t.user_id     = b.user_id
                         AND t.category_id = b.category_id
                         AND t.type       = 'expense'
                         AND YEAR(t.date)  = YEAR(CURDATE())
                         AND MONTH(t.date) = MONTH(CURDATE())
GROUP BY b.budget_id, b.user_id, u.name, c.category_name, c.icon, b.monthly_limit, b.alert_percent;

-- 4. Recurring expenses view
CREATE OR REPLACE VIEW vw_recurring_expenses AS
SELECT
    t.user_id,
    c.category_name,
    t.description,
    t.amount,
    t.recur_interval,
    t.date          AS last_occurrence,
    CASE t.recur_interval
        WHEN 'monthly' THEN t.amount * 12
        WHEN 'weekly'  THEN t.amount * 52
        WHEN 'daily'   THEN t.amount * 365
        WHEN 'yearly'  THEN t.amount
        ELSE t.amount * 12
    END             AS annual_cost
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
WHERE t.is_recurring = TRUE AND t.type = 'expense'
ORDER BY t.user_id, annual_cost DESC;

-- 5. Account balance summary
CREATE OR REPLACE VIEW vw_account_summary AS
SELECT
    a.user_id,
    u.name,
    a.account_name,
    a.account_type,
    a.balance                                      AS current_balance,
    COALESCE(inc.total, 0)                         AS total_income_this_month,
    COALESCE(exp.total, 0)                         AS total_expense_this_month,
    a.currency
FROM accounts a
JOIN users u ON a.user_id = u.user_id
LEFT JOIN (
    SELECT account_id, SUM(amount) AS total
    FROM transactions
    WHERE type = 'income'
      AND MONTH(date) = MONTH(CURDATE())
      AND YEAR(date)  = YEAR(CURDATE())
    GROUP BY account_id
) inc ON a.account_id = inc.account_id
LEFT JOIN (
    SELECT account_id, SUM(amount) AS total
    FROM transactions
    WHERE type = 'expense'
      AND MONTH(date) = MONTH(CURDATE())
      AND YEAR(date)  = YEAR(CURDATE())
    GROUP BY account_id
) exp ON a.account_id = exp.account_id;

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- 1. Add a new transaction & update account balance
CREATE PROCEDURE sp_add_transaction(
    IN  p_user_id       INT,
    IN  p_account_id    INT,
    IN  p_category_id   INT,
    IN  p_amount        DECIMAL(12,2),
    IN  p_type          ENUM('income','expense','transfer'),
    IN  p_description   VARCHAR(255),
    IN  p_date          DATE,
    IN  p_is_recurring  BOOLEAN,
    IN  p_interval      ENUM('daily','weekly','monthly','yearly'),
    OUT p_txn_id        INT
)
BEGIN
    DECLARE v_current_balance DECIMAL(12,2);

    -- Validate account belongs to user
    SELECT balance INTO v_current_balance
    FROM accounts
    WHERE account_id = p_account_id AND user_id = p_user_id;

    IF v_current_balance IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account not found or does not belong to this user';
    END IF;

    -- Check sufficient funds for expense
    IF p_type = 'expense' AND v_current_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    INSERT INTO transactions
        (user_id, account_id, category_id, amount, type, description, date, is_recurring, recur_interval)
    VALUES
        (p_user_id, p_account_id, p_category_id, p_amount, p_type, p_description, p_date, p_is_recurring, p_interval);

    SET p_txn_id = LAST_INSERT_ID();
END$$

-- 2. Monthly spending report for a user
CREATE PROCEDURE sp_monthly_report(
    IN p_user_id INT,
    IN p_year    INT,
    IN p_month   INT
)
BEGIN
    SELECT
        c.category_name,
        c.icon,
        SUM(t.amount)                                       AS total_spent,
        COUNT(*)                                            AS num_transactions,
        b.monthly_limit,
        ROUND(SUM(t.amount) / b.monthly_limit * 100, 1)    AS pct_of_budget
    FROM transactions t
    JOIN categories c ON t.category_id = c.category_id
    LEFT JOIN budgets b ON b.user_id = t.user_id AND b.category_id = t.category_id
    WHERE t.user_id = p_user_id
      AND t.type    = 'expense'
      AND YEAR(t.date)  = p_year
      AND MONTH(t.date) = p_month
    GROUP BY c.category_id, c.category_name, c.icon, b.monthly_limit
    ORDER BY total_spent DESC;
END$$

-- 3. Transfer between accounts
CREATE PROCEDURE sp_transfer(
    IN p_user_id    INT,
    IN p_from_acct  INT,
    IN p_to_acct    INT,
    IN p_amount     DECIMAL(12,2),
    IN p_note       VARCHAR(255)
)
BEGIN
    DECLARE v_from_balance DECIMAL(12,2);
    DECLARE transfer_cat   INT;

    SELECT balance INTO v_from_balance
    FROM accounts WHERE account_id = p_from_acct AND user_id = p_user_id;

    IF v_from_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance for transfer';
    END IF;

    SELECT category_id INTO transfer_cat FROM categories WHERE category_name = 'Transport' LIMIT 1;

    INSERT INTO transactions (user_id, account_id, category_id, amount, type, description, date)
    VALUES (p_user_id, p_from_acct, transfer_cat, p_amount, 'transfer', CONCAT('Transfer out: ', p_note), CURDATE());

    INSERT INTO transactions (user_id, account_id, category_id, amount, type, description, date)
    VALUES (p_user_id, p_to_acct,   transfer_cat, p_amount, 'transfer', CONCAT('Transfer in: ',  p_note), CURDATE());
END$$

-- 4. Savings prediction (next 3 months)
CREATE PROCEDURE sp_savings_prediction(IN p_user_id INT)
BEGIN
    SELECT
        mo,
        avg_income,
        avg_expense,
        avg_income - avg_expense                                            AS avg_savings,
        ROUND((avg_income - avg_expense) * 3, 2)                           AS predicted_3m_savings,
        ROUND((avg_income - avg_expense) / avg_income * 100, 1)            AS savings_rate_pct
    FROM (
        SELECT
            MONTH(date) AS mo,
            SUM(CASE WHEN type='income'  THEN amount ELSE 0 END) AS avg_income,
            SUM(CASE WHEN type='expense' THEN amount ELSE 0 END) AS avg_expense
        FROM transactions
        WHERE user_id = p_user_id
          AND date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
        GROUP BY MONTH(date)
    ) monthly_data;
END$$

DELIMITER ;

-- ============================================================
-- TRIGGERS
-- ============================================================

DELIMITER $$

-- 1. Auto-update account balance on INSERT
CREATE TRIGGER trg_balance_after_insert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF NEW.type = 'income' THEN
        UPDATE accounts SET balance = balance + NEW.amount WHERE account_id = NEW.account_id;
    ELSEIF NEW.type = 'expense' THEN
        UPDATE accounts SET balance = balance - NEW.amount WHERE account_id = NEW.account_id;
    END IF;
END$$

-- 2. Auto-reverse balance on DELETE
CREATE TRIGGER trg_balance_after_delete
AFTER DELETE ON transactions
FOR EACH ROW
BEGIN
    IF OLD.type = 'income' THEN
        UPDATE accounts SET balance = balance - OLD.amount WHERE account_id = OLD.account_id;
    ELSEIF OLD.type = 'expense' THEN
        UPDATE accounts SET balance = balance + OLD.amount WHERE account_id = OLD.account_id;
    END IF;
END$$

-- 3. Auto-adjust balance on UPDATE
CREATE TRIGGER trg_balance_after_update
AFTER UPDATE ON transactions
FOR EACH ROW
BEGIN
    -- Reverse old effect
    IF OLD.type = 'income' THEN
        UPDATE accounts SET balance = balance - OLD.amount WHERE account_id = OLD.account_id;
    ELSEIF OLD.type = 'expense' THEN
        UPDATE accounts SET balance = balance + OLD.amount WHERE account_id = OLD.account_id;
    END IF;
    -- Apply new effect
    IF NEW.type = 'income' THEN
        UPDATE accounts SET balance = balance + NEW.amount WHERE account_id = NEW.account_id;
    ELSEIF NEW.type = 'expense' THEN
        UPDATE accounts SET balance = balance - NEW.amount WHERE account_id = NEW.account_id;
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- ADVANCED QUERIES
-- ============================================================

-- 1. Monthly Spending Summary
SELECT user_id, YEAR(date) AS yr, MONTH(date) AS mo, SUM(amount) AS total_spent
FROM transactions
WHERE type = 'expense'
GROUP BY user_id, YEAR(date), MONTH(date)
ORDER BY user_id, yr, mo;

-- 2. Top Spending Categories
SELECT c.category_name, c.icon, SUM(t.amount) AS total,
       ROUND(SUM(t.amount) * 100 / (SELECT SUM(amount) FROM transactions WHERE type='expense'), 1) AS pct
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
WHERE t.type = 'expense'
GROUP BY c.category_id, c.category_name, c.icon
ORDER BY total DESC;

-- 3. Budget Exceeded Alert
SELECT
    c.category_name,
    c.icon,
    SUM(t.amount)   AS spent,
    b.monthly_limit,
    SUM(t.amount) - b.monthly_limit AS over_budget_by
FROM transactions t
JOIN budgets b     ON t.category_id = b.category_id AND t.user_id = b.user_id
JOIN categories c  ON c.category_id = t.category_id
WHERE t.type = 'expense'
  AND MONTH(t.date) = MONTH(CURDATE())
  AND YEAR(t.date)  = YEAR(CURDATE())
GROUP BY c.category_name, c.icon, b.monthly_limit
HAVING spent > b.monthly_limit;

-- 4. Rank Expenses per Category (Window Function)
SELECT
    category_id,
    description,
    amount,
    date,
    RANK()      OVER (PARTITION BY category_id ORDER BY amount DESC)   AS rank_in_category,
    DENSE_RANK() OVER (PARTITION BY category_id ORDER BY amount DESC)  AS dense_rank_in_cat,
    SUM(amount)  OVER (PARTITION BY category_id)                       AS category_total,
    ROUND(amount / SUM(amount) OVER (PARTITION BY category_id) * 100, 1) AS pct_of_category
FROM transactions
WHERE type = 'expense'
ORDER BY category_id, rank_in_category;

-- 5. Running balance per account
SELECT
    t.account_id,
    t.date,
    t.description,
    t.type,
    t.amount,
    SUM(CASE WHEN t.type='income' THEN t.amount ELSE -t.amount END)
        OVER (PARTITION BY t.account_id ORDER BY t.date, t.transaction_id) AS running_balance
FROM transactions t
ORDER BY t.account_id, t.date;

-- 6. Month-over-month spending change
SELECT
    curr.user_id,
    curr.mo         AS current_month,
    curr.total_spent AS current_spending,
    prev.total_spent AS previous_spending,
    ROUND((curr.total_spent - prev.total_spent) / prev.total_spent * 100, 1) AS pct_change
FROM (
    SELECT user_id, MONTH(date) AS mo, SUM(amount) AS total_spent
    FROM transactions WHERE type='expense' AND YEAR(date)=YEAR(CURDATE())
    GROUP BY user_id, MONTH(date)
) curr
LEFT JOIN (
    SELECT user_id, MONTH(date) AS mo, SUM(amount) AS total_spent
    FROM transactions WHERE type='expense' AND YEAR(date)=YEAR(CURDATE())
    GROUP BY user_id, MONTH(date)
) prev ON curr.user_id = prev.user_id AND curr.mo = prev.mo + 1;
