#!/bin/zsh
# Sinh private/keys.json từ vault/secrets.json cho tool theo chuẩn brain gốc.
#
# Nguồn thật vẫn là vault: xoay token ở vault rồi chạy lại file này, đừng sửa tay keys.json.
# Chỉ gồm nhóm skill `secrets` xác nhận là của chủ brain — key của người khác (mcp_*, figma,
# google, datpmt) cố ý không sang. Giá trị đi file → file, không qua argv, không in ra.
emulate -L zsh
set -e
R=${0:A:h:h}
umask 077
chmod 700 $R/private

jq '{slack, gitlab, shopify_booking, shopify_course}
    | map_values(with_entries(select((.key | startswith("_") | not) and .value != "" and .value != null)))
    | .slack.user_token = .slack.personal_access_token
    | . + {_comment: "Sinh từ vault bằng tools/sync-private-keys.sh — đừng sửa tay, đừng commit."}' \
  $R/vault/secrets.json > $R/private/keys.json.tmp
mv $R/private/keys.json.tmp $R/private/keys.json
print "private/keys.json: $(jq 'del(._comment) | keys | length' $R/private/keys.json) nhóm"
