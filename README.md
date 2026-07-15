# downloadak3alaya

.htaccess
AddType video/mp4 .mp4
AddType video/webm .webm
AddType application/octet-stream .mp4




# --- MIME types ---
AddType video/mp4 .mp4
AddType video/webm .webm
AddType audio/mpeg .mp3
AddType font/woff2 .woff2
AddType application/wasm .wasm

# --- Enable byte-range requests (critical for video seeking) ---
<IfModule mod_headers.c>
  Header set Accept-Ranges bytes
</IfModule>


