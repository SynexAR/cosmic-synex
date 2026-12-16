#!/bin/bash
# generate-theme-bundles.sh — Builds the Synex versions of the built-in COSMIC
# theme bundles ("cosmic-dark" and "cosmic-light") from the already patched
# Synex defaults, so that picking those bundles (e.g. in cosmic-initial-setup)
# keeps the Synex theme, fonts and background.
#
#   Theme      <- cosmic-settings/resources/default_schema/com.system76.CosmicTheme.<Mode>/v2/*
#   Builder    <- cosmic-settings/resources/default_schema/com.system76.CosmicTheme.<Mode>.Builder/v2/*
#   Background <- cosmic-bg/data/<mode>/v1/all
#
# Each bundle part is stored by upstream as a single RON file named "base".
# This script joins the per-key files of the default schema into that file.
#
# Must run AFTER the cosmic-settings and cosmic-bg patches have been applied.
#
# Usage:
#   ./generate-theme-bundles.sh /path/to/cosmic-epoch

set -eu

EPOCH="${1:-$(pwd)}"
SETTINGS_SCHEMA="$EPOCH/cosmic-settings/resources/default_schema"
BG_DATA="$EPOCH/cosmic-bg/data"
BUNDLES_SCHEMA="$EPOCH/cosmic-theme-bundles/resources/default_schema"

for d in "$SETTINGS_SCHEMA" "$BG_DATA" "$BUNDLES_SCHEMA"; do
    if [ ! -d "$d" ]; then
        echo "ERROR: directory not found: $d"
        exit 1
    fi
done

# Join a per-key config directory into a single RON struct.
# Continuation lines of each value get 4 extra spaces of indentation.
join_keys() {
    local src="$1" key value
    echo "("
    for path in $(find "$src" -maxdepth 1 -type f | sort); do
        key="$(basename "$path")"
        value="$(sed '1!s/^/    /' "$path")"
        printf '    %s: %s,\n' "$key" "$value"
    done
    printf ')'
}

for mode in dark light; do
    case "$mode" in
        dark)  Mode="Dark"  ;;
        light) Mode="Light" ;;
    esac
    slug="cosmic-$mode"
    bundle="$BUNDLES_SCHEMA/com.system76.CosmicThemeBundle.$slug"

    for part in Theme Builder Background; do
        if [ ! -d "$bundle.$part" ]; then
            echo "ERROR: upstream bundle part not found: $bundle.$part"
            exit 1
        fi
    done

    join_keys "$SETTINGS_SCHEMA/com.system76.CosmicTheme.$Mode/v2" \
        > "$bundle.Theme/v2/base"
    join_keys "$SETTINGS_SCHEMA/com.system76.CosmicTheme.$Mode.Builder/v2" \
        > "$bundle.Builder/v2/base"
    cp "$BG_DATA/$mode/v1/all" "$bundle.Background/v1/base"

    echo "  [GEN]  $slug (Theme, Builder, Background)"
done
