-- =====================================================================
-- NOTE - Master Data
-- =====================================================================

-- ตารางสถานะกลาง (Master) ใช้อ้างอิงสถานะให้ตารางอื่น ๆ ทั้งระบบ
CREATE TABLE statuses (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- ข้อมูลหลักของสถานะ
    code VARCHAR(100) NOT NULL,          -- รหัสสถานะ (ไม่ซ้ำ)
    name_th VARCHAR(255) NOT NULL,              -- ชื่อสถานะ (ไทย)
    name_en VARCHAR(255),                       -- ชื่อสถานะ (อังกฤษ)
    description TEXT,                            -- คำอธิบายเพิ่มเติม

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================================
-- NOTE - Users
-- =====================================================================

-- ประเภทของผู้ใช้ (นักเรียน, ที่ปรึกษา, เมนเทอร์, แอดมิน)
CREATE TABLE user_types (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    status_id UUID REFERENCES statuses(id) NOT NULL,    -- สถานะของประเภทผู้ใช้

    -- ข้อมูลหลักของประเภทผู้ใช้
    code VARCHAR(100) NOT NULL,                 -- STUDENT, ADVISOR, MENTOR, ADMIN
    name_th VARCHAR(255) NOT NULL,              -- ชื่อประเภท (ไทย)
    name_en VARCHAR(255),                       -- ชื่อประเภท (อังกฤษ)
    description TEXT,                            -- คำอธิบายเพิ่มเติม

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ผู้ใช้งานในระบบ พร้อมข้อมูล login และการรักษาความปลอดภัยของบัญชี
CREATE TABLE users (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    user_type_id UUID REFERENCES user_types(id) NOT NULL,   -- ประเภทของผู้ใช้

    -- ข้อมูลโปรไฟล์ผู้ใช้
    username VARCHAR(255) NOT NULL,             -- ชื่อผู้ใช้สำหรับ login
    profile_url TEXT,                           -- URL รูปโปรไฟล์
    code VARCHAR(100) NOT NULL,                 -- รหัสประจำตัวผู้ใช้
    name_th VARCHAR(255) NOT NULL,              -- ชื่อ (ไทย)
    name_en VARCHAR(255),                       -- ชื่อ (อังกฤษ)
    email VARCHAR(255) NOT NULL,                -- อีเมล

    -- ข้อมูลด้านความปลอดภัย / การเข้าสู่ระบบ
    password TEXT NOT NULL,                      -- รหัสผ่าน (hash)
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,   -- เปิด/ปิดการใช้งานบัญชี
    failed_login_attempts  INT NOT NULL DEFAULT 0,      -- จำนวนครั้งที่ login ล้มเหลว
    locked_until            TIMESTAMP,                  -- ล็อกบัญชีถึงเวลาใด
    last_login_at           TIMESTAMP,                  -- เวลา login ล่าสุด
    password_changed_at    TIMESTAMP,                   -- เวลาที่เปลี่ยนรหัสผ่านล่าสุด
    must_change_password   BOOLEAN NOT NULL DEFAULT FALSE,     -- บังคับให้เปลี่ยนรหัสผ่านครั้งถัดไป

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- กลุ่มผู้ใช้ (สำหรับจัดกลุ่ม / อ้างอิงในการทำงานอื่น ๆ)
CREATE TABLE groups (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- ข้อมูลหลักของกลุ่ม
    name_th VARCHAR(255) NOT NULL,              -- ชื่อกลุ่ม (ไทย)
    name_en VARCHAR(255),                       -- ชื่อกลุ่ม (อังกฤษ)
    description TEXT,                            -- คำอธิบายเพิ่มเติม

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE group_members (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    group_id UUID REFERENCES groups(id) NOT NULL,   -- กลุ่มผู้ใช้
    user_id UUID REFERENCES users(id) NOT NULL,     -- ผู้ใช้ในกลุ่ม

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================================
-- NOTE - Group Permissions (ระบบสิทธิ์การใช้งาน)
-- =====================================================================

-- เมนูในระบบ (รองรับเมนูแบบลำดับชั้น parent-child)
CREATE TABLE menus (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    parent_id UUID REFERENCES menus(id) NULL,   -- เมนูแม่ (self-reference), NULL = เมนูระดับบนสุด

    -- ข้อมูลหลักของเมนู
    name_th VARCHAR(255) NOT NULL,              -- ชื่อเมนู (ไทย)
    name_en VARCHAR(255),                       -- ชื่อเมนู (อังกฤษ)
    path VARCHAR(255),                          -- เส้นทาง/URL ของเมนู
    icon VARCHAR(100),                          -- ไอคอนของเมนู
    sort_order DECIMAL(10, 2) DEFAULT 0,        -- ลำดับการแสดงผล

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- การกระทำที่ทำได้ในแต่ละเมนู (VIEW, CREATE, UPDATE, DELETE)
CREATE TABLE menu_actions (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    menu_id UUID REFERENCES menus(id) NOT NULL, -- เมนูที่การกระทำนี้อยู่

    -- ข้อมูลหลักของการกระทำ
    acl_action VARCHAR(100) NOT NULL,           -- VIEW, CREATE, UPDATE, DELETE
    description TEXT,                            -- คำอธิบายเพิ่มเติม

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ชุดสิทธิ์การใช้งาน (Permission Set / Role)
CREATE TABLE group_permissions (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    status_id UUID REFERENCES statuses(id) NOT NULL,    -- สถานะของชุดสิทธิ์

    -- ข้อมูลหลักของชุดสิทธิ์
    code VARCHAR(100) NOT NULL UNIQUE,             -- รหัสชุดสิทธิ์ (ไม่ซ้ำ)
    name_th VARCHAR(255) NOT NULL,                 -- ชื่อชุดสิทธิ์ (ไทย)
    name_en VARCHAR(255),                          -- ชื่อชุดสิทธิ์ (อังกฤษ)
    description TEXT,                                -- คำอธิบายเพิ่มเติม

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- รายละเอียดสิทธิ์ในแต่ละชุด (ชุดสิทธิ์ทำ action ใดในเมนูใดได้บ้าง)
CREATE TABLE group_permission_details (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    group_permission_id UUID REFERENCES group_permissions(id) NOT NULL, -- ชุดสิทธิ์
    menu_action_id UUID REFERENCES menu_actions(id) NOT NULL,           -- การกระทำในเมนูที่อนุญาต

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- การกำหนดชุดสิทธิ์ให้กับผู้ใช้ (ผู้ใช้คนไหนได้ชุดสิทธิ์ใด)
CREATE TABLE group_permission_users (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    user_id UUID REFERENCES users(id) NOT NULL,                         -- ผู้ใช้
    group_permission_id UUID REFERENCES group_permissions(id) NOT NULL, -- ชุดสิทธิ์ที่ได้รับ

    -- Audit fields (ข้อมูลการสร้าง/แก้ไข)
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================================
-- NOTE - Audit Logs (บันทึกการใช้งาน / ประวัติการเปลี่ยนแปลง)
-- =====================================================================

-- เซสชันการเข้าสู่ระบบ (เก็บ refresh token สำหรับต่ออายุ / เพิกถอนการ login)
CREATE TABLE user_sessions (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    user_id UUID NOT NULL REFERENCES users(id),     -- ผู้ใช้เจ้าของเซสชัน

    -- ข้อมูลเซสชัน / อุปกรณ์ที่ใช้
    refresh_token TEXT NOT NULL,               -- เก็บ hash ไม่ใช่ตัว token ดิบ
    ip_address VARCHAR(100),                     -- IP ที่เข้าใช้งาน (รองรับ IPv6)
    user_agent TEXT,                            -- device/browser info

    -- ข้อมูลอายุ / สถานะของเซสชัน
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,  -- เวลาออกโทเคน
    expires_at TIMESTAMP NOT NULL,             -- เวลาหมดอายุ
    revoked_at TIMESTAMP,                       -- NULL = ยัง active, มีค่า = ถูก logout/revoke แล้ว
    revoked_reason VARCHAR(100)                  -- 'logout' | 'expired' | 'admin_revoke' | 'password_changed'
);

-- บันทึกประวัติการเข้า/ออกระบบของผู้ใช้ (Login / Logout)
CREATE TABLE user_auth_logs (
    -- Primary Key
    id BIGSERIAL PRIMARY KEY,

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    status_id UUID REFERENCES statuses(id) NOT NULL,
    user_id UUID REFERENCES users(id),         -- nullable ถ้าอยากรองรับกรณี login ด้วย email ที่ไม่มีในระบบ

    -- ข้อมูลเหตุการณ์ login
    action VARCHAR(100) NOT NULL,               -- LOGIN | LOGOUT
    fail_reason VARCHAR(255),                  -- 'invalid_password' | 'account_suspended' | 'account_locked'
    ip_address VARCHAR(100),                    -- IPv6
    user_agent TEXT,                           -- device/browser info

    -- ข้อมูลเวลาที่เกิดเหตุการณ์
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- บันทึกประวัติการทำงานทั่วทั้งระบบ (สร้าง/แก้ไข/ลบ ข้อมูล)
CREATE TABLE audit_logs (
    -- Primary Key
    id                  BIGSERIAL PRIMARY KEY,

    -- ข้อมูลเหตุการณ์ (Event)
    event_code          VARCHAR(100) NOT NULL, -- CREATE_USER, UPDATE_USER, DELETE_USER, LOGIN, LOGOUT, etc.
    event_name          VARCHAR(255) NOT NULL, -- Create User, Update User, Delete User, Login, Logout, etc.
    module_code         VARCHAR(100) NOT NULL, -- USER_MANAGEMENT, GROUP_MANAGEMENT, PERMISSION_MANAGEMENT, etc.
    module_name         VARCHAR(255),          -- User Management, Group Management, Permission Management, etc.

    -- ข้อมูล Entity ที่ถูกกระทำ
    entity_type         VARCHAR(100),          -- USER, GROUP, PERMISSION, etc.
    entity_id           VARCHAR(255),          -- id ของ entity ที่เกี่ยวข้อง
    action_type         VARCHAR(100) NOT NULL,  -- CREATE, UPDATE, DELETE, LOGIN, LOGOUT, etc.
    description         TEXT,                  -- คำอธิบายเหตุการณ์

    -- ข้อมูลผู้กระทำ (Actor)
    actor_type          VARCHAR(100) NOT NULL,  -- ประเภทผู้กระทำ
    actor_id            VARCHAR(255),          -- id ผู้กระทำ
    actor_name          VARCHAR(255),          -- ชื่อผู้กระทำ
    source_type         VARCHAR(100) NOT NULL,  -- API, SYSTEM, PEOPLE

    -- ข้อมูลเวลาที่เกิดเหตุการณ์
    status              BOOLEAN NOT NULL DEFAULT TRUE, -- สถานะของ log (active/inactive)
    created_at          TIMESTAMP NOT NULL DEFAULT NOW()
);

-- รายละเอียดการเปลี่ยนแปลงแต่ละ field (เก็บค่าเดิม/ค่าใหม่ของ audit_logs)
CREATE TABLE audit_log_details (
    -- Primary Key
    id                  BIGSERIAL PRIMARY KEY,

    -- Foreign Keys (ความสัมพันธ์กับตารางอื่น)
    audit_log_id        BIGINT REFERENCES audit_logs(id) NOT NULL,        -- อ้างอิงไปยัง audit_logs(id)

    -- ข้อมูลการเปลี่ยนแปลงค่า
    field_name          VARCHAR(255) NOT NULL,  -- name, email, password, etc.
    old_value           TEXT,                   -- ค่าเดิมก่อนแก้ไข
    new_value           TEXT                    -- ค่าใหม่หลังแก้ไข
);

-- =====================================================================
-- NOTE - Table Comments (คำอธิบายระดับตาราง)
-- =====================================================================

-- Master Data
COMMENT ON TABLE statuses                IS 'ตารางสถานะกลาง (Master) ใช้อ้างอิงสถานะให้ตารางอื่น ๆ ทั้งระบบ';

-- Users
COMMENT ON TABLE user_types              IS 'ประเภทของผู้ใช้ เช่น STUDENT, ADVISOR, MENTOR, ADMIN';
COMMENT ON TABLE users                   IS 'ผู้ใช้งานในระบบ พร้อมข้อมูลโปรไฟล์ การเข้าสู่ระบบ และความปลอดภัยของบัญชี';
COMMENT ON TABLE groups                  IS 'กลุ่มผู้ใช้ สำหรับจัดกลุ่มและอ้างอิงในการทำงานอื่น ๆ';
COMMENT ON TABLE group_members           IS 'สมาชิกของกลุ่ม (ผู้ใช้คนใดอยู่ในกลุ่มใดบ้าง)';

-- Group Permissions (ระบบสิทธิ์การใช้งาน)
COMMENT ON TABLE menus                   IS 'เมนูในระบบ รองรับเมนูแบบลำดับชั้น (parent-child)';
COMMENT ON TABLE menu_actions            IS 'การกระทำที่ทำได้ในแต่ละเมนู เช่น VIEW, CREATE, UPDATE, DELETE';
COMMENT ON TABLE group_permissions       IS 'ชุดสิทธิ์การใช้งาน (Permission Set / Role)';
COMMENT ON TABLE group_permission_details IS 'รายละเอียดสิทธิ์ในแต่ละชุด (ชุดสิทธิ์ทำ action ใดในเมนูใดได้บ้าง)';
COMMENT ON TABLE group_permission_users  IS 'การกำหนดชุดสิทธิ์ให้กับผู้ใช้ (ผู้ใช้คนใดได้ชุดสิทธิ์ใด)';

-- Audit Logs (บันทึกการใช้งาน / ประวัติการเปลี่ยนแปลง)
COMMENT ON TABLE user_sessions           IS 'เซสชันการเข้าสู่ระบบ เก็บ refresh token สำหรับต่ออายุ / เพิกถอนการ login';
COMMENT ON TABLE user_auth_logs          IS 'บันทึกประวัติการเข้า/ออกระบบของผู้ใช้ (Login / Logout)';
COMMENT ON TABLE audit_logs              IS 'บันทึกประวัติการทำงานทั่วทั้งระบบ (สร้าง/แก้ไข/ลบ ข้อมูล)';
COMMENT ON TABLE audit_log_details       IS 'รายละเอียดการเปลี่ยนแปลงแต่ละ field (เก็บค่าเดิม/ค่าใหม่ของ audit_logs)';
