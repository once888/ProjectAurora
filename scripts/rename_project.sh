#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  cat <<'USAGE'
Usage: ./scripts/rename_project.sh <old-symbolic-name> <new-symbolic-name> [old-bundle-id] [new-bundle-id]

Examples:
  ./scripts/rename_project.sh ProjectAurora Starboard
  ./scripts/rename_project.sh ProjectAurora Starboard com.example.ProjectAurora com.example.Starboard

The script will:
  1. Replace textual occurrences of <old-symbolic-name> with <new-symbolic-name> across source, config, and project files.
  2. Optionally replace bundle identifiers when both optional arguments are supplied.
  3. Rename files and directories whose names contain <old-symbolic-name>.

Make sure you commit or stash your work before running this script. Review the git diff afterwards.
USAGE
  exit 1
fi

OLD_NAME="$1"
NEW_NAME="$2"
OLD_BUNDLE_ID="${3:-}"
NEW_BUNDLE_ID="${4:-}"

info() {
  printf "[rename] %s\n" "$1"
}

replace_in_files() {
  local search="$1"
  local replace="$2"
  local desc="$3"

  info "Replacing ${desc}: ${search} -> ${replace}"

  export OLD_TEXT="$search" NEW_TEXT="$replace"
  find . \
    \( -path '*/.git/*' -o -path '*/DerivedData/*' -o -path '*/xcuserdata/*' -o -path '*/build/*' -o -path './scripts/*' \) -prune \
    -o -type f \
    \( -name '*.swift' -o -name '*.plist' -o -name '*.pbxproj' -o -name '*.xcworkspace' -o -name '*.xcodeproj' -o -name '*.md' -o -name '*.entitlements' -o -name '*.json' -o -name '*.yaml' -o -name '*.yml' -o -name '*.xcconfig' -o -name '*.swiftpm' -o -name '*.xcscheme' -o -name '*.sh' \) \
    -print0 | xargs -0 perl -0pi -e 's/\Q$ENV{OLD_TEXT}\E/$ENV{NEW_TEXT}/g'
  unset OLD_TEXT NEW_TEXT
}

rename_paths() {
  local search="$1"
  local replace="$2"

  info "Renaming file & directory names containing '${search}'"

  find . -depth \
    \( -path '*/.git/*' -o -path '*/DerivedData/*' -o -path '*/xcuserdata/*' -o -path './build/*' \) -prune \
    -o -name "*${search}*" -print0 | while IFS= read -r -d '' path; do
      parent="$(dirname "$path")"
      base="$(basename "$path")"
      new_base="${base//${search}/${replace}}"
      if [[ "$base" != "$new_base" ]]; then
        info "  → ${path}"
        mv "$path" "${parent}/${new_base}"
      fi
    done
}

# 1. Replace textual occurrences of the symbolic name
replace_in_files "$OLD_NAME" "$NEW_NAME" "symbolic name"

# 2. Replace bundle IDs if provided
if [[ -n "$OLD_BUNDLE_ID" && -n "$NEW_BUNDLE_ID" ]]; then
  replace_in_files "$OLD_BUNDLE_ID" "$NEW_BUNDLE_ID" "bundle identifier"
else
  info "Skipping bundle identifier replacement (not provided)."
fi

# 3. Rename files and directories that include the old name
rename_paths "$OLD_NAME" "$NEW_NAME"

# 4. Remind the user to update scheme display names if needed
cat <<REMINDER

Next steps:
  • Open the Xcode project to verify the scheme / workspace names match the new branding.
  • Review the git diff and run a clean build:
      xcodebuild -project ${NEW_NAME}.xcodeproj -scheme ${NEW_NAME} build
    (adjust the command if you keep a different scheme or project filename.)
  • Update any third-party service dashboards (Firebase, etc.) with the new bundle ID.

REMINDER
