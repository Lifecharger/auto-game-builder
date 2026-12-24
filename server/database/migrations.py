"""Database schema migrations."""

MIGRATIONS = [
    # Version 1: Initial schema
    """
    CREATE TABLE IF NOT EXISTS schema_version (
        version INTEGER PRIMARY KEY,
        applied_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS apps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        slug TEXT NOT NULL UNIQUE,
        project_path TEXT NOT NULL,
        app_type TEXT NOT NULL DEFAULT 'flutter',
        current_version TEXT DEFAULT '',
        package_name TEXT DEFAULT '',
        build_command TEXT DEFAULT '',
        build_output_path TEXT DEFAULT '',
        claude_md_path TEXT DEFAULT '',
        fix_strategy TEXT DEFAULT 'claude',
        status TEXT DEFAULT 'idle',
        last_build_at TEXT,
        last_fix_at TEXT,
        notes TEXT DEFAULT '',
        tech_stack TEXT DEFAULT '{}',
        mcp_config_path TEXT DEFAULT '',
        automation_script_path TEXT DEFAULT '',
        is_archived INTEGER DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS issues (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id INTEGER NOT NULL REFERENCES apps(id),
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        category TEXT NOT NULL DEFAULT 'bug',
        priority INTEGER DEFAULT 3,
        status TEXT DEFAULT 'open',
        source TEXT DEFAULT 'manual',
        raw_data TEXT DEFAULT '',
        fix_prompt TEXT DEFAULT '',
        fix_result TEXT DEFAULT '',
        fix_session_id INTEGER,
        assigned_ai TEXT DEFAULT '',
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS autofix_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id INTEGER NOT NULL REFERENCES apps(id),
        issue_id INTEGER,
        ai_tool TEXT NOT NULL DEFAULT 'claude',
        prompt_used TEXT NOT NULL DEFAULT '',
        status TEXT DEFAULT 'pending',
        exit_code INTEGER,
        log_file_path TEXT DEFAULT '',
        duration_seconds INTEGER,
        error_message TEXT DEFAULT '',
        files_changed TEXT DEFAULT '[]',
        started_at TEXT,
        completed_at TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS builds (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id INTEGER NOT NULL REFERENCES apps(id),
        build_type TEXT NOT NULL DEFAULT 'appbundle',
        version TEXT DEFAULT '',
        status TEXT DEFAULT 'pending',
        output_path TEXT DEFAULT '',
        log_output TEXT DEFAULT '',
        duration_seconds INTEGER,
        started_at TEXT,
        completed_at TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS version_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id INTEGER NOT NULL REFERENCES apps(id),
        old_version TEXT NOT NULL,
        new_version TEXT NOT NULL,
        bump_type TEXT DEFAULT '',
        changed_by TEXT DEFAULT 'manual',
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS app_templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        app_type TEXT NOT NULL DEFAULT 'flutter',
        description TEXT DEFAULT '',
        default_build_command TEXT DEFAULT '',
        default_build_output TEXT DEFAULT '',
        default_prompt_template TEXT DEFAULT '',
        tech_stack TEXT DEFAULT '{}',
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE INDEX IF NOT EXISTS idx_issues_app_id ON issues(app_id);
    CREATE INDEX IF NOT EXISTS idx_issues_status ON issues(status);
    CREATE INDEX IF NOT EXISTS idx_issues_category ON issues(category);
    CREATE INDEX IF NOT EXISTS idx_autofix_sessions_app_id ON autofix_sessions(app_id);
    CREATE INDEX IF NOT EXISTS idx_autofix_sessions_status ON autofix_sessions(status);
    CREATE INDEX IF NOT EXISTS idx_builds_app_id ON builds(app_id);
    CREATE INDEX IF NOT EXISTS idx_builds_status ON builds(status);
    """,
    # Version 2: App groups + icon paths
    """
    ALTER TABLE apps ADD COLUMN group_name TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN icon_path TEXT DEFAULT '';

    CREATE TABLE IF NOT EXISTS app_groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT DEFAULT '',
        color TEXT DEFAULT '#3498db',
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );
    """,
    # Version 3: Publish status
    """
    ALTER TABLE apps ADD COLUMN publish_status TEXT DEFAULT 'development';
    """,
    # Version 4: Build targets per app (JSON)
    """
    ALTER TABLE apps ADD COLUMN build_targets TEXT DEFAULT '{}';
    """,
    # Version 5: App link URLs
    """
    ALTER TABLE apps ADD COLUMN github_url TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN play_store_url TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN website_url TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN console_url TEXT DEFAULT '';
    """,
    # Version 6: Asset Pipeline tables
    """
    CREATE TABLE IF NOT EXISTS pipeline_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        rating TEXT NOT NULL DEFAULT 'teen',
        phase TEXT NOT NULL DEFAULT 'idle',
        message TEXT DEFAULT '',
        source_folder TEXT DEFAULT '',
        total_assets INTEGER DEFAULT 0,
        processed_assets INTEGER DEFAULT 0,
        tagged_count INTEGER DEFAULT 0,
        matched_count INTEGER DEFAULT 0,
        failed_count INTEGER DEFAULT 0,
        started_at TEXT,
        completed_at TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS pipeline_assets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER REFERENCES pipeline_sessions(id),
        filename TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL DEFAULT 'image',
        rating TEXT DEFAULT '',
        collection TEXT DEFAULT '',
        status TEXT NOT NULL DEFAULT 'pending',
        tags TEXT DEFAULT '',
        description TEXT DEFAULT '',
        adult_score INTEGER DEFAULT 0,
        racy_score INTEGER DEFAULT 0,
        violence_score INTEGER DEFAULT 0,
        safety_level TEXT DEFAULT '',
        voyeur_risk TEXT DEFAULT '',
        context_flag TEXT DEFAULT '',
        skin_exposure TEXT DEFAULT '',
        pose_type TEXT DEFAULT '',
        framing TEXT DEFAULT '',
        clothing_coverage TEXT DEFAULT '',
        paired_asset_id INTEGER,
        thumbnail_path TEXT DEFAULT '',
        metadata_json TEXT DEFAULT '{}',
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS pipeline_collections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        rating TEXT NOT NULL DEFAULT 'teen',
        folder_path TEXT DEFAULT '',
        asset_count INTEGER DEFAULT 0,
        max_items INTEGER,
        is_pushed INTEGER DEFAULT 0,
        pushed_at TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE INDEX IF NOT EXISTS idx_pipeline_assets_session ON pipeline_assets(session_id);
    CREATE INDEX IF NOT EXISTS idx_pipeline_assets_status ON pipeline_assets(status);
    CREATE INDEX IF NOT EXISTS idx_pipeline_assets_rating ON pipeline_assets(rating);
    CREATE INDEX IF NOT EXISTS idx_pipeline_collections_rating ON pipeline_collections(rating);
    """,
    # Version 7: Asset catalog table
    """
    CREATE TABLE IF NOT EXISTS asset_catalog (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        filename TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL DEFAULT 'image',
        rating TEXT NOT NULL DEFAULT 'teen',
        collection TEXT NOT NULL DEFAULT '',
        slot_number INTEGER NOT NULL DEFAULT 0,
        tags TEXT DEFAULT '',
        description TEXT DEFAULT '',
        adult_score INTEGER DEFAULT 0,
        racy_score INTEGER DEFAULT 0,
        violence_score INTEGER DEFAULT 0,
        safety_level TEXT DEFAULT '',
        voyeur_risk TEXT DEFAULT '',
        context_flag TEXT DEFAULT '',
        skin_exposure TEXT DEFAULT '',
        pose_type TEXT DEFAULT '',
        framing TEXT DEFAULT '',
        clothing_coverage TEXT DEFAULT '',
        metadata_json TEXT DEFAULT '{}',
        is_pushed INTEGER DEFAULT 0,
        pushed_at TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE UNIQUE INDEX IF NOT EXISTS idx_catalog_unique ON asset_catalog(rating, collection, slot_number, file_type);
    CREATE INDEX IF NOT EXISTS idx_catalog_rating ON asset_catalog(rating);
    CREATE INDEX IF NOT EXISTS idx_catalog_collection ON asset_catalog(rating, collection);
    CREATE INDEX IF NOT EXISTS idx_catalog_tags ON asset_catalog(tags);
    """,
    # Version 8: Add updated_at to builds and autofix_sessions for delta sync
    """
    ALTER TABLE builds ADD COLUMN updated_at TEXT NOT NULL DEFAULT '';
    ALTER TABLE autofix_sessions ADD COLUMN updated_at TEXT NOT NULL DEFAULT '';
    UPDATE builds SET updated_at = created_at WHERE updated_at = '';
    UPDATE autofix_sessions SET updated_at = created_at WHERE updated_at = '';
    """,
    # Version 9: Deletion tracking for delta sync
    """
    CREATE TABLE IF NOT EXISTS deleted_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id INTEGER NOT NULL,
        app_id INTEGER,
        deleted_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE INDEX IF NOT EXISTS idx_deleted_records_time ON deleted_records(deleted_at);
    """,
    # Version 10: Remember the Play track of the last successful upload
    """
    ALTER TABLE apps ADD COLUMN last_upload_track TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN last_upload_at TEXT;
    """,
    # Version 11: In-game bug reports / suggestions pulled from the game-reports
    # Cloudflare Worker. `id` is the worker's uuid (TEXT), so INSERT OR IGNORE
    # makes the pull idempotent. `app_id` is resolved from the package name and
    # may be NULL when a report arrives from a package AGB doesn't know yet.
    """
    CREATE TABLE IF NOT EXISTS reports (
        id TEXT PRIMARY KEY,
        app_id INTEGER,
        package TEXT NOT NULL DEFAULT '',
        category TEXT NOT NULL DEFAULT 'other',
        message TEXT NOT NULL DEFAULT '',
        app_version TEXT DEFAULT '',
        platform TEXT DEFAULT '',
        install_id TEXT DEFAULT '',
        shot_count INTEGER DEFAULT 0,
        status TEXT DEFAULT 'open',
        received_at TEXT DEFAULT '',
        pulled_at TEXT NOT NULL DEFAULT (datetime('now')),
        closed_at TEXT
    );

    CREATE INDEX IF NOT EXISTS idx_reports_app_id ON reports(app_id);
    CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status);
    """,
    # Version 12: device metadata (brand, model, os version, sdk, ...) as an
    # opaque JSON blob on each report, mirrored from the worker's `meta` field.
    """
    ALTER TABLE reports ADD COLUMN meta TEXT NOT NULL DEFAULT '{}';
    """,
    # Version 13: notes for the owner written by automations (weekly report,
    # Play review replies, ...). Kept apart from tasks (app work) and reports
    # (player bug reports). `note_key` lets a rerun replace its own note.
    """
    CREATE TABLE IF NOT EXISTS notices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        source TEXT NOT NULL DEFAULT '',
        title TEXT NOT NULL DEFAULT '',
        body TEXT NOT NULL DEFAULT '',
        note_key TEXT UNIQUE,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
    );

    CREATE INDEX IF NOT EXISTS idx_notices_created ON notices(created_at);
    """,
    # Version 14: iOS build and upload tracking + Apple App Store metadata
    """
    ALTER TABLE apps ADD COLUMN last_ios_upload_track TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN last_ios_upload_at TEXT;
    ALTER TABLE apps ADD COLUMN last_ios_build_status TEXT DEFAULT '';
    ALTER TABLE apps ADD COLUMN apple_app_id TEXT DEFAULT '';
    """,
    # Version 15: iOS App Store URL
    """
    ALTER TABLE apps ADD COLUMN app_store_url TEXT DEFAULT '';
    """,
    # Version 16: multi-user. Additive only: a new users table, new nullable /
    # defaulted columns, no rewrite or drop of existing data. User 1 is the
    # implicit admin that the settings.json key maps to, so every existing app
    # (owner default 1), build and notice stays the admin's.
    """
    CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'member')),
        api_key_hash TEXT NOT NULL DEFAULT '',
        projects_root TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        active INTEGER NOT NULL DEFAULT 1
    );
    CREATE UNIQUE INDEX IF NOT EXISTS idx_users_key_hash ON users(api_key_hash) WHERE api_key_hash != '';
    INSERT OR IGNORE INTO users (id, name, role, api_key_hash) VALUES (1, 'admin', 'admin', '');

    ALTER TABLE apps ADD COLUMN owner_user_id INTEGER NOT NULL DEFAULT 1;
    ALTER TABLE apps ADD COLUMN play_account TEXT;
    ALTER TABLE apps ADD COLUMN git_ssh_key_path TEXT NOT NULL DEFAULT '';
    CREATE INDEX IF NOT EXISTS idx_apps_owner ON apps(owner_user_id);

    ALTER TABLE builds ADD COLUMN started_by_user_id INTEGER;
    ALTER TABLE notices ADD COLUMN user_id INTEGER;
    """,
    # Version 17: store status memory + promote history. Additive only.
    # store_status keeps the last answer of Google Play / App Store Connect
    # per app and store (JSON), so the phone shows it instantly and a failed
    # refresh keeps the last known good data next to its error.
    # store_promotions records every promote / attach / submit-for-review.
    """
    CREATE TABLE IF NOT EXISTS store_status (
        app_id INTEGER NOT NULL,
        store TEXT NOT NULL CHECK (store IN ('play', 'apple')),
        data TEXT NOT NULL DEFAULT '{}',
        refreshed_at TEXT,
        error TEXT NOT NULL DEFAULT '',
        error_at TEXT,
        PRIMARY KEY (app_id, store)
    );

    CREATE TABLE IF NOT EXISTS store_promotions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id INTEGER NOT NULL,
        store TEXT NOT NULL,
        action TEXT NOT NULL,
        from_track TEXT NOT NULL DEFAULT '',
        to_track TEXT NOT NULL DEFAULT '',
        version TEXT NOT NULL DEFAULT '',
        build_ref TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'ok',
        error TEXT NOT NULL DEFAULT '',
        user_id INTEGER,
        user_name TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL DEFAULT (datetime('now'))
    );
    CREATE INDEX IF NOT EXISTS idx_store_promotions_app ON store_promotions(app_id, created_at);
    """,
    # Version 18: marks on player reports (core/report_marks.py). robot = sent
    # by Google's pre-launch test; test_build = the version was not public yet
    # (NULL = not known).
    """
    ALTER TABLE reports ADD COLUMN robot INTEGER NOT NULL DEFAULT 0;
    ALTER TABLE reports ADD COLUMN test_build INTEGER;
    """,
]


def get_migration_count() -> int:
    return len(MIGRATIONS)
