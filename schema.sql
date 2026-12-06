CREATE DATABASE IF NOT EXISTS csms_db;
USE csms_db;

CREATE TABLE CUSTOMER (
    Customer_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Address TEXT
);

CREATE TABLE USER (
    User_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NULL,
    Username VARCHAR(50) UNIQUE NOT NULL,
    Password_Hash VARCHAR(255) NOT NULL,
    Role ENUM('Customer', 'Credit_Analyst', 'Administrator') NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Account_Status ENUM('Active', 'Suspended', 'Inactive') DEFAULT 'Active',
    FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE SET NULL
);

CREATE TABLE CREDIT_SCORE (
    Score_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NOT NULL,
    Score_Value INT NOT NULL CHECK (Score_Value BETWEEN 300 AND 900),
    Score_Date DATE NOT NULL,
    Score_Range VARCHAR(30) NOT NULL,
    Score_Source VARCHAR(50) DEFAULT 'Internal CSMS Engine',
    FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE CASCADE
);

CREATE TABLE CREDIT_ACCOUNT (
    Account_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NOT NULL,
    Account_Type ENUM('Credit_Card', 'Personal_Loan', 'Home_Loan', 'Auto_Loan') NOT NULL,
    Credit_Limit DECIMAL(12, 2) NOT NULL,
    Outstanding_Balance DECIMAL(12, 2) NOT NULL,
    Account_Status ENUM('Active', 'Closed', 'Defaulted') DEFAULT 'Active',
    FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE CASCADE
);

CREATE TABLE PAYMENT_HISTORY (
    Payment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Account_ID INT NOT NULL,
    Customer_ID INT NOT NULL,
    Payment_Amount DECIMAL(12, 2) NOT NULL,
    Payment_Date DATE NOT NULL,
    Payment_Status ENUM('On-Time', 'Late', 'Missed') NOT NULL,
    FOREIGN KEY (Account_ID) REFERENCES CREDIT_ACCOUNT(Account_ID) ON DELETE CASCADE,
    FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE CASCADE
);

CREATE TABLE CREDIT_REPORT (
    Report_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NOT NULL,
    Report_Date DATE NOT NULL,
    Report_Summary TEXT NOT NULL,
    Report_Source VARCHAR(50) DEFAULT 'CSMS',
    FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE CASCADE
);

CREATE TABLE DISPUTE (
    Dispute_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NOT NULL,
    Issue_Description TEXT NOT NULL,
    Submission_Date DATE NOT NULL,
    Dispute_Status ENUM('Pending', 'Under_Review', 'Resolved', 'Rejected') DEFAULT 'Pending',
    FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID) ON DELETE CASCADE
);