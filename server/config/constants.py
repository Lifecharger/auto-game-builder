"""Supported technology stacks and how they are detected."""

# ── Supported Technology Stacks ──────────────────────────────────

TECH_STACKS = {
    "flutter": {
        "name": "Flutter",
        "detect_file": "pubspec.yaml",
        "version_file": "pubspec.yaml",
        "version_pattern": r"version:\s*(.+)",
        "default_build_cmd": 'flutter build appbundle --release',
        "default_build_output": "build/app/outputs/bundle/release/app-release.aab",
        "package_detect": "android/app/src/main/AndroidManifest.xml",
        "scaffold_cmd": "flutter create {slug}",
    },
    "godot": {
        "name": "Godot 4.x",
        "detect_file": "project.godot",
        "version_file": "export_presets.cfg",
        "version_pattern": r'version/name="(.+)"',
        "default_build_cmd": 'godot --headless --export-release "Android" build/{slug}.apk',
        "default_build_output": "build/{slug}.apk",
        "package_detect": None,
        "scaffold_cmd": None,
    },
    "unity": {
        "name": "Unity 6 (Android)",
        # ProjectVersion.txt is the one file every Unity project has and nothing
        # else does; Assets/ alone is far too common a folder name.
        "detect_file": "ProjectSettings/ProjectVersion.txt",
        "version_file": "ProjectSettings/ProjectSettings.asset",
        "version_pattern": r"bundleVersion:\s*(.+)",
        "default_build_cmd": None,   # built from unity_path, see core/deploy_engine.py
        "default_build_output": "build/{slug}.aab",
        "package_detect": "ProjectSettings/ProjectSettings.asset",
        "scaffold_cmd": None,
    },
    "phaser": {
        "name": "Phaser (Web + Android)",
        "detect_file": "capacitor.config.ts",
        "version_file": "package.json",
        "version_pattern": r'"version":\s*"(.+)"',
        "default_build_cmd": 'npm install && npm run build && npx cap sync android && cd android && gradlew.bat bundleRelease',
        "default_build_output": "android/app/build/outputs/bundle/release/app-release.aab",
        "package_detect": "capacitor.config.ts",
        "scaffold_cmd": None,  # scaffolding is custom, handled in create_new_app
    },
    "react_native": {
        "name": "React Native",
        "detect_file": "package.json",
        "version_file": "package.json",
        "version_pattern": r'"version":\s*"(.+)"',
        "default_build_cmd": "npx react-native build-android --mode=release",
        "default_build_output": "android/app/build/outputs/bundle/release/app-release.aab",
        "package_detect": "android/app/src/main/AndroidManifest.xml",
        "scaffold_cmd": "npx react-native init {name}",
    },
    "python": {
        "name": "Python",
        "detect_file": "pyproject.toml",
        "version_file": "pyproject.toml",
        "version_pattern": r'version\s*=\s*"(.+)"',
        "default_build_cmd": "python -m build",
        "default_build_output": "dist/",
        "package_detect": None,
        "scaffold_cmd": None,
    },
    "custom": {
        "name": "Custom",
        "detect_file": None,
        "version_file": None,
        "version_pattern": None,
        "default_build_cmd": None,
        "default_build_output": None,
        "package_detect": None,
        "scaffold_cmd": None,
    },
}

# Marker-file detection is order-sensitive: the first stack whose detect_file
# is present wins. Unity comes before Godot because a project migrated from
# Godot can still carry a stale project.godot next to ProjectSettings/, and
# Phaser comes before React Native because a Capacitor project also has a
# package.json. Anything not listed here is never auto-detected.
DETECTION_ORDER = (
    "unity",
    "flutter",
    "phaser",
    "godot",
    "react_native",
    "python",
)
