/* 
This file is used SOLELY to set-up the database, the FIRST time it is run. Running it subsequently will 
DELETE all existing data in the database. Do NOT run it arbitrarily.
*/ 



DROP DATABASE IF EXISTS TBD_DB; -- Deletes everything.
CREATE DATABASE TBD_DB;

use TBD_DB;

-- Create the tables.

CREATE TABLE user( 
	/*
		Defines the user account, not to be conflated with Account (see below).
    */
	user_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
	email_address VARCHAR(255) NOT NULL UNIQUE,
    credential VARCHAR(255) NOT NULL, -- Encrypted password
    settings_json BLOB NOT NULL -- Supports up to 65 KB; can be expanded if needed
);
  
CREATE TABLE account (
	/*
	A user-created container representing one real world source of money, such as a checking account, 
    cash wallet, or credit card. Account types are checking, savings, credit, and cash.
    */
    user_id INT UNSIGNED NOT NULL,
    account_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    account_name VARCHAR(255) DEFAULT 'unnamed account',
    account_type ENUM('checking', 'savings', 'credit', 'cash') NOT NULL,
    CONSTRAINT FK_account_user_id
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);

CREATE TABLE category (
	/*
	Pairs a human readable label with an integer ID for use in transactions and budget_entries
	Allows flexibility vis-a-vis category quantity, which allows for custom categories to be added.
    Associated with user_ids to allow categories to only be visible to the relevant user
	*/
	category_label VARCHAR(255) NOT NULL,
    category_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNSIGNED NOT NULL, -- Default categories are associated with User 1, whose categories are visible to everyone.
    CONSTRAINT FK_category_user_id
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);

-- Creating User 1, who defines default categories
INSERT INTO user(user_id, email_address, credential, settings_json) VALUES (1, 'Default', 'default', '{}');

-- Default categories
INSERT INTO category(category_label, user_id)
VALUES ('Rent', 1), ('Utilities', 1), ('Bills', 1), ('Groceries', 1), ('Dining', 1), ('Entertainment', 1), ('Transportation', 1), 
		('Health and Wellness', 1), ('Shopping', 1), ('Education', 1), ('Income', 1), ('Other', 1);

CREATE TABLE transaction(
	/*
	Represents the exchange of currency between an account and an outside source/sink.
	*/
	account_id BIGINT UNSIGNED NOT NULL,
    transaction_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    delta DECIMAL(22, 10) NOT NULL, -- This pessimistically assumes up to a trillion USD with extra precision for currency conversion.
    transaction_label VARCHAR(255) NOT NULL,
    transaction_description VARCHAR(4095) DEFAULT '',
    category INT UNSIGNED NOT NULL,
    transaction_date DATE NOT NULL,
    CONSTRAINT FK_transaction_account_id
    FOREIGN KEY (account_id) REFERENCES account(account_id),
    CONSTRAINT FK_transaction_category
    FOREIGN KEY (category) REFERENCES category(category_id)
);

CREATE TABLE budget(
	/*
    Connects users with budget_entry
    Defines a budget ID to associate categories on a monthly basis
    */
	month DATE,
    user_id INT UNSIGNED NOT NULL,
    budget_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    CONSTRAINT FK_budget_user_id
    FOREIGN KEY (user_id) REFERENCES user(user_id),
    CONSTRAINT budget_unique
    UNIQUE(month, user_id)
);

CREATE TABLE budget_entry(
	/*
    Defines the components of a budget by associating a budget with up to one quantity per category
    Ex: budget defines "November 2024", budget_entry defines "Rent - $2500"
    */
	budget_entry_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
	budget_id BIGINT UNSIGNED NOT NULL,
    category INT UNSIGNED NOT NULL,
    allotted DECIMAL(22, 10) NOT NULL, -- This pessimistically assumes up to a trillion USD with extra precision for currency conversion.
     
	CONSTRAINT budget_entry_category_unique
	UNIQUE(budget_id, category),
    CONSTRAINT FK_budget_entry_budget_id
    FOREIGN KEY (budget_id) REFERENCES budget(budget_id),
    CONSTRAINT FK_budget_entry_category
    FOREIGN KEY (category) REFERENCES category(category_id)
);

CREATE table failed_attempt(
	/*
	Used to track failed login attempts. Tracks which users, at what time.
	*/
	username_entry VARCHAR(255),
    logtime DATETIME,
    event_id BIGINT AUTO_INCREMENT PRIMARY KEY
);

SHOW TABLES; -- Shows that tables exist



/*
-- Test cases
INSERT INTO user(email_address, credential, settings_json)
VALUES ('bob@hotmail.com', 'bobizcool', '{}');

SELECT * FROM user; -- Passes

INSERT INTO account(user_id, account_name, account_type)
VALUES (1, 'Bob\'s checking', 'checking'),
		(1, 'Bob\'s savings', 'savings');

SELECT * FROM account; -- Passes

INSERT INTO transaction(account_id, delta, category, transaction_date) 
VALUES (1, -100, 1, CURDATE());
INSERT INTO transaction(account_id, delta, category, transaction_date) 
VALUES (2, 100, 1, CURDATE() - 1);

SELECT * FROM transaction; -- Passes

INSERT INTO budget(month, user_id)
VALUES ('2026-09-01', 1);

SELECT * FROM budget; -- Passes

INSERT INTO budget_entry(budget_id, category, allotted) VALUES 
(1, 1, 50),
(1, 2, 75);

SELECT * FROM budget_entry; -- Passes
*/