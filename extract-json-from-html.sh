bash << 'EOF'
set -euo pipefail

HTML_FILE="/Users/721938/Downloads/deploy-6b06cc44a861db8996a43f96/index.html"
OUT_JSON="dreamcastgames.json"

awk '
function json_escape(s) {
  gsub(/\\/, "\\\\", s)
  gsub(/"/, "\\\"", s)
  gsub(/\r/, "", s)
  gsub(/\n/, "\\n", s)
  return s
}

BEGIN {
  in_card = 0
  title = ""
  slug = ""
  cover_id = ""
  cover_url = ""
  count = 0
  printf "[\n"
}

/<div class="dreamcast-card"/ {
  in_card = 1
  title = ""
  slug = ""
  cover_id = ""
  cover_url = ""
}

in_card {
  line = $0
  if (match(line, /data-title="[^"]*"/)) {
    title = substr(line, RSTART + 12, RLENGTH - 13)
  }
  if (match(line, /data-formatted-title="[^"]*"/)) {
    slug = substr(line, RSTART + 22, RLENGTH - 23)
  }
  if (match(line, /data-cover-id="[^"]*"/)) {
    cover_id = substr(line, RSTART + 15, RLENGTH - 16)
  }
  if (cover_url == "" && match(line, /<img[^>]*src="[^"]*"/)) {
    img_tag = substr(line, RSTART, RLENGTH)
    if (match(img_tag, /src="[^"]*"/)) {
      cover_url = substr(img_tag, RSTART + 5, RLENGTH - 6)
    }
  }
  if (index(line, "</button>") > 0 || index(line, "</div>\n    </div>") > 0 || (count > 0 && index(line, "</div>") > 0 && title != "" && cover_url != "")) {
    if (title != "") {
      if (count > 0) printf ",\n"
      printf "  {\n"
      printf "    \"title\": \"%s\",\n", json_escape(title)
      printf "    \"formatted_title\": \"%s\",\n", json_escape(slug)
      printf "    \"cover_id\": \"%s\",\n", json_escape(cover_id)
      printf "    \"cover_url\": \"%s\"\n", json_escape(cover_url)
      printf "  }"
      count++
      in_card = 0
      title = ""
      slug = ""
      cover_id = ""
      cover_url = ""
    }
  }
}

END {
  printf "\n]\n"
  print "Extracted " count " games." > "/dev/stderr"
}
' "$HTML_FILE" | sed '/^[[:space:]]*$/d' > "$OUT_JSON"

ls -lh "$OUT_JSON"
EOF
