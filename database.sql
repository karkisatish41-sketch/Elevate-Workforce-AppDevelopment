-- =========================================================================
-- ELEVATE WORKFORCE SOLUTIONS - LOCAL DATABASE SCHEMAS FOR WINDOWS / XAMPP
-- Import this SQL file into your local phpMyAdmin (http://localhost/phpmyadmin)
-- =========================================================================

CREATE DATABASE IF NOT EXISTS elevate_db;
USE elevate_db;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(50) PRIMARY KEY,
  email VARCHAR(100) UNIQUE NOT NULL,
  fullName VARCHAR(100) NOT NULL,
  role VARCHAR(20) NOT NULL, -- 'seeker', 'company', 'admin'
  phone VARCHAR(100),
  profileImage TEXT,
  createdAt VARCHAR(50) NOT NULL,
  isBlocked BOOLEAN DEFAULT FALSE
);

-- 2. Passwords Table (to hash password storage)
CREATE TABLE IF NOT EXISTS passwords (
  userId VARCHAR(50) PRIMARY KEY,
  passwordHash VARCHAR(255) NOT NULL,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. Companies Table
CREATE TABLE IF NOT EXISTS companies (
  id VARCHAR(50) PRIMARY KEY,
  userId VARCHAR(50) NOT NULL,
  name VARCHAR(150) NOT NULL,
  location VARCHAR(150) NOT NULL,
  logo TEXT NOT NULL,
  website VARCHAR(150),
  tagline TEXT,
  description TEXT,
  industry VARCHAR(100) NOT NULL,
  size VARCHAR(50) NOT NULL,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Job Categories Table
CREATE TABLE IF NOT EXISTS categories (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  icon VARCHAR(50) NOT NULL,
  count INT DEFAULT 0
);

-- 5. Jobs Table
CREATE TABLE IF NOT EXISTS jobs (
  id VARCHAR(50) PRIMARY KEY,
  companyId VARCHAR(50) NOT NULL,
  companyName VARCHAR(150) NOT NULL,
  companyLogo TEXT NOT NULL,
  title VARCHAR(150) NOT NULL,
  description TEXT NOT NULL,
  salary VARCHAR(100) NOT NULL,
  location VARCHAR(150) NOT NULL,
  category VARCHAR(100) NOT NULL,
  experienceLevel VARCHAR(50) NOT NULL, -- 'Entry', 'Mid-Level', 'Senior', 'Lead'
  jobType VARCHAR(50) NOT NULL, -- 'Full-time', 'Contract', 'Freelance', 'Part-time'
  workPreference VARCHAR(50) NOT NULL, -- 'Remote', 'Hybrid', 'On-site'
  deadline VARCHAR(50) NOT NULL,
  isFeatured BOOLEAN DEFAULT FALSE,
  createdAt VARCHAR(50) NOT NULL,
  FOREIGN KEY (companyId) REFERENCES companies(id) ON DELETE CASCADE
);

-- 6. Applications Table (Supports storing custom PDF CV files as base64 strings directly in localhost database)
CREATE TABLE IF NOT EXISTS applications (
  id VARCHAR(50) PRIMARY KEY,
  jobId VARCHAR(50) NOT NULL,
  jobTitle VARCHAR(150) NOT NULL,
  companyId VARCHAR(50) NOT NULL,
  companyName VARCHAR(150) NOT NULL,
  companyLogo TEXT NOT NULL,
  userId VARCHAR(50) NOT NULL,
  userName VARCHAR(100) NOT NULL,
  userEmail VARCHAR(100) NOT NULL,
  resumeUrl TEXT,
  resumeFileName VARCHAR(255),
  resumeBase64 LONGTEXT, -- Stores binary documents encoded as Base64 safely under localhost
  coverLetter TEXT,
  status VARCHAR(50) NOT NULL, -- 'Applied', 'Shortlisted', 'Technical', 'Interview', 'Offer', 'Rejected'
  appliedAt VARCHAR(50) NOT NULL,
  FOREIGN KEY (jobId) REFERENCES jobs(id) ON DELETE CASCADE,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

-- 7. Notifications Table
CREATE TABLE IF NOT EXISTS notifications (
  id VARCHAR(50) PRIMARY KEY,
  userId VARCHAR(50) NOT NULL,
  title VARCHAR(150) NOT NULL,
  message TEXT NOT NULL,
  isRead BOOLEAN DEFAULT FALSE,
  createdAt VARCHAR(50) NOT NULL,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

-- 8. Saved Jobs Table
CREATE TABLE IF NOT EXISTS saved_jobs (
  id VARCHAR(50) PRIMARY KEY,
  userId VARCHAR(50) NOT NULL,
  jobId VARCHAR(50) NOT NULL,
  savedAt VARCHAR(50) NOT NULL,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (jobId) REFERENCES jobs(id) ON DELETE CASCADE
);

-- 9. Activity Logs Table
CREATE TABLE IF NOT EXISTS activity_logs (
  id VARCHAR(50) PRIMARY KEY,
  userId VARCHAR(50) NOT NULL,
  action VARCHAR(100) NOT NULL,
  details TEXT NOT NULL,
  ipAddress VARCHAR(50),
  createdAt VARCHAR(50) NOT NULL,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

-- 10. Admin Logs Table
CREATE TABLE IF NOT EXISTS admin_logs (
  id VARCHAR(50) PRIMARY KEY,
  adminId VARCHAR(50) NOT NULL,
  action VARCHAR(100) NOT NULL,
  targetId VARCHAR(50),
  details TEXT NOT NULL,
  createdAt VARCHAR(50) NOT NULL,
  FOREIGN KEY (adminId) REFERENCES users(id) ON DELETE CASCADE
);

-- =========================================================================
-- INITIAL SEED DATA FOR NEW LOCAL BASES
-- =========================================================================

-- Seed Job Categories
INSERT INTO categories (id, name, icon, count) VALUES
('cat-tech', 'Technology', 'deployed_code', 420),
('cat-design', 'Design', 'palette', 280),
('cat-marketing', 'Marketing', 'campaign', 190),
('cat-product', 'Product Management', 'developer_board', 110),
('cat-finance', 'Finance & Fintech', 'payments', 180),
('cat-customer', 'Customer Success', 'support_agent', 120)
ON DUPLICATE KEY UPDATE name=VALUES(name);

-- Seed Initial System Users
-- Passwords are SHA-256('password123') = 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'
-- except 'admin@elevate.com' which is SHA-256('admin123') = 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3'
INSERT INTO users (id, email, fullName, role, phone, profileImage, createdAt, isBlocked) VALUES
('usr-alex', 'seeker@elevate.com', 'Alex Mercer', 'seeker', '+977-9851012345', 'https://lh3.googleusercontent.com/aida-public/AB6AXuDKEOQacaJbtfTW2p_lRwW7gjaIDx99AclAHI0BJ_t9tu-G4_ezp4ZwHrk_YWaG52nDyMPAfxiYIxA7SEHR0xCaeCHZZqEWppLI07nQaRSsSEPNkw-GZJeSwJVMpWgJweYKALmUi467RxcJ60wBvKbbc3RgeO-GBskVY8qE2_WElIHc3hR3f81NRspvcVJAhm5QHmWRTUt4-KvEi7bAScRGYocu2zF64aRLb45yWMWR1tPq-2_zwcCjsWHmAxbM9QNYfla_F6bhz04', '2026-01-15T00:00:00.000Z', FALSE),
('usr-sarah', 'sarah@elevate.com', 'Sarah Chen', 'seeker', '+977-9841234567', 'https://lh3.googleusercontent.com/aida-public/AB6AXuD7pS5pZvp-1lPm32hAjzgPPAuMMVa45tmNcJqlkAFkZ0vWhEvBhR4Zaso6vXWARdWKCiRiNZWZMIajkTKqkwuJuXYpn8qPyxPcSfhru0MdF1AcEOQcDVz_JyHjcUDVuRA1p_l41YIb8hPsFQYwER4UMf12xahlWGGzcxWx1HUxUUxBiINGWWE-ubZmt2uuBkbMPhgvp7VZIw4p5eJ2t1jmxCXjB8mVchk33Sk3el_cJQbBger37FtW_iJyyAwHrnSmTYprz50Mgz0', '2026-02-10T00:00:00.000Z', FALSE),
('usr-marcus', 'marcus@elevate.com', 'Marcus Knight', 'seeker', '+977-9801234567', 'https://lh3.googleusercontent.com/aida-public/AB6AXuCfHwli2wutmoK-G5ZeYCu5Ur7h1GllxT5F8NqLnYI4fY_LXpcFYIhTPMcG1teMqLNgIuQulEdS3y-_VOl6LrPW7lXiXoRtLecx8IjtZIk3QKIbg-XLjss_M2DbhnZwf-luxpivfYyryvlQDPcWd5W7n2joGNPJGk6kKLq3dN1JC4tBkWwqOUMZ8-oc9VrLAC62UGuuZ60KiAObgcfiQahrvGMObkk4_5taYxRSILXhnhRhAbdF2y5gJlVXP_Idk_tB-n58c-I3-Sc', '2026-03-01T00:00:00.000Z', FALSE),
('usr-quantum', 'company@elevate.com', 'Quantum Systems Rep', 'company', '+977-9811223344', NULL, '2025-11-20T00:00:00.000Z', FALSE),
('usr-nexus', 'nexus@elevate.com', 'Nexus Cloud Rep', 'company', '+977-9822334455', NULL, '2025-12-05T00:00:00.000Z', FALSE),
('usr-fintech', 'fintech@elevate.com', 'Fintech Global Rep', 'company', '+977-9833445566', NULL, '2026-01-20T00:00:00.000Z', FALSE),
('usr-admin', 'admin@elevate.com', 'Ananda Shrestha', 'admin', '+977-9851088888', NULL, '2025-01-01T00:00:00.000Z', FALSE),
-- Also pre-adding user subedisushant781@gmail.com to guarantee successful login
('usr-sushant', 'subedisushant781@gmail.com', 'Sushant Subedi', 'seeker', '+977-9851234567', NULL, '2026-05-25T08:00:00.000Z', FALSE)
ON DUPLICATE KEY UPDATE email=VALUES(email);

-- Seed Initial Passwords
INSERT INTO passwords (userId, passwordHash) VALUES
('usr-alex', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
('usr-sarah', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
('usr-marcus', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
('usr-quantum', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
('usr-nexus', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
('usr-fintech', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
('usr-admin', 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3'),
('usr-sushant', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f')
ON DUPLICATE KEY UPDATE passwordHash=VALUES(passwordHash);

-- Seed Companies
INSERT INTO companies (id, userId, name, location, logo, website, tagline, description, industry, size) VALUES
('com-quantum', 'usr-quantum', 'Quantum Systems', 'Zurich, Switzerland (Nepal Center)', 'https://lh3.googleusercontent.com/aida-public/AB6AXuBka_V1Q5gzXq5DNhlsFIJWcOkMgM34XOwNKMxQmX86UG7ybh08lBb8z7B1P1FPUHhjyt47-Dfv-8dENxle73m8gAgAfD6JTqDxQCN0vp2ss2xP08fuB-2uck30_Z3amDhAb3eOQZcsqyYejNmu3zRwtqc2RBqAULffsbjHgH9wRD24MdoftIBE9OFeexjR_NoUg7jZzR5THDAymZsVj3vRGAMXrS2yNO4nQE5W_6Qh50zNLjzQYalrr6svI1WXSe8hqo06L6eBAok', 'quantum-systems.ch', 'Precision technology and automated visual rendering systems.', 'Quantum Systems is a market leader in delivering complex engineering, architectural simulation, and hardware solutions globally, with a robust development hub established in Lalitpur, Nepal.', 'Technology', '500-1000 employees'),
('com-nexus', 'usr-nexus', 'Nexus Cloud Systems', 'San Francisco, CA (Remote Friendly)', 'https://lh3.googleusercontent.com/aida-public/AB6AXuBka_V1Q5gzXq5DNhlsFIJWcOkMgM34XOwNKMxQmX86UG7ybh08lBb8z7B1P1FPUHhjyt47-Dfv-8dENxle73m8gAgAfD6JTqDxQCN0vp2ss2xP08fuB-2uck30_Z3amDhAb3eOQZcsqyYejNmu3zRwtqc2RBqAULffsbjHgH9wRD24MdoftIBE9OFeexjR_NoUg7jZzR5THDAymZsVj3vRGAMXrS2yNO4nQE5W_6Qh50zNLjzQYalrr6svI1WXSe8hqo06L6eBAok', 'nexuscloud.io', 'Scale your enterprise operations on an invisible elastic fabric.', 'Nexus Cloud provides automated serverless orchestration, enterprise dashboards, and secure matching layers for world-class technical agencies.', 'Design', '100-250 employees'),
('com-fintech', 'usr-fintech', 'Fintech Global', 'New York, NY', 'https://lh3.googleusercontent.com/aida-public/AB6AXuAW0Vl1RImGy8e81np1NuVwQLZDBXKv7xK0lvFEGWGWZTjKFXOn9vdPeDxAv3QUXICgw1uf1AlgKwiUUaE0zAv_j6HwlolpXcgLgyw7zftdWbNJNov1GEayyu_cyVH_h2l7j4txHWsdHMKdpDT9uFR5_eUa5CMPs4qQ0F6aqwAZDLTGRvyuc9b2xyzEUMgcqy5tkUO-EzXV7t0bJtj3_gurLbvyrQcC_1PaqczeSPwq5jEZm58d68KzJavtjdddnA_PrrchRWutoAE', 'fintechglobal.net', 'Fast, cryptographically secure banking APIs.', 'Fintech Global provides unified cross-border payment gateways, micro-savings APIs, and financial tools serving major banks in South Asia and North America.', 'Technology', '250-500 employees')
ON DUPLICATE KEY UPDATE name=VALUES(name);
