#!/usr/bin/env bash
# vikunja-image-comment.sh - upload an image to a Vikunja task and post it as an inline image comment.
# SECURITY: NEVER print, cat, or read out the .env file next to this script.
# It holds a secret API token. Source it silently only, never echo its values.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/.env" # provides VIKUNJA_URL and VIKUNJA_API_TOKEN - never print these

if [ "$#" -lt 2 ]; then
  echo "usage: $(basename "$0") <task_id> <image_file> [comment_text]" >&2
  exit 1
fi

TASK_ID="$1"
IMAGE_FILE="$2"
COMMENT_TEXT="${3:-Screenshot:}"

UPLOAD_RESP="$(curl -s -X PUT "$VIKUNJA_URL/tasks/$TASK_ID/attachments" \
  -H "Authorization: Bearer $VIKUNJA_API_TOKEN" \
  -F "files=@$IMAGE_FILE")"

ATTACH_ID="$(printf '%s' "$UPLOAD_RESP" | python3 -c 'import json,sys; print(json.load(sys.stdin)["success"][0]["id"])')"

IMAGE_URL="$VIKUNJA_URL/tasks/$TASK_ID/attachments/$ATTACH_ID"
CHECK="$(curl -s -o /dev/null -w '%{http_code} %{content_type}' "$IMAGE_URL" \
  -H "Authorization: Bearer $VIKUNJA_API_TOKEN")"
echo "attachment $ATTACH_ID verifies as: $CHECK" >&2

COMMENT_JSON="$(python3 -c 'import html,json,sys; print(json.dumps({"comment": sys.argv[1]}))' \
  "<p>$(python3 -c 'import html,sys; print(html.escape(sys.argv[1]))' "$COMMENT_TEXT")</p><img data-src=\"$IMAGE_URL\" src=\"#\" id=\"tiptap-image-$TASK_ID-$ATTACH_ID\"><p></p>")"

# Vikunja stores comments as HTML rich text, so raw markdown would show up
# literally. Mirror exactly what the web UI inserts when you drop an image
# into a comment: an <img> with the attachment URL in data-src, src="#"
# and id="tiptap-image-<task>-<attachment>". The frontend swaps the image
# in at render time (loading it authenticated).
curl -s -X PUT "$VIKUNJA_URL/tasks/$TASK_ID/comments" \
  -H "Authorization: Bearer $VIKUNJA_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$COMMENT_JSON"
echo
