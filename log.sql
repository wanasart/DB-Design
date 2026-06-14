CREATE TABLE audit_logs (
    id                  BIGSERIAL PRIMARY KEY,

    event_code          VARCHAR(100) NOT NULL,
    event_name          VARCHAR(255) NOT NULL,

    module_code         VARCHAR(100) NOT NULL,
    module_name         VARCHAR(255),

    entity_type         VARCHAR(100),
    entity_id           VARCHAR(255),

    action_type         VARCHAR(50) NOT NULL,

    description         TEXT,

    actor_type          VARCHAR(50) NOT NULL,
    actor_id            VARCHAR(255),
    actor_name          VARCHAR(255),

    source_type         VARCHAR(50) NOT NULL,
    
    ip_address          INET,
    user_agent          TEXT,

    status              VARCHAR(20) DEFAULT 'SUCCESS',

    created_at          TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE audit_log_details (
    id                  BIGSERIAL PRIMARY KEY,
    audit_log_id        BIGINT NOT NULL,

    field_name          VARCHAR(255) NOT NULL,

    old_value           TEXT,
    new_value           TEXT,

    FOREIGN KEY (audit_log_id)
        REFERENCES audit_logs(id)
);

CREATE TABLE audit_log_metadata (
    id                  BIGSERIAL PRIMARY KEY,
    audit_log_id        BIGINT NOT NULL,

    meta_key            VARCHAR(255) NOT NULL,
    meta_value          TEXT,

    FOREIGN KEY (audit_log_id)
        REFERENCES audit_logs(id)
);