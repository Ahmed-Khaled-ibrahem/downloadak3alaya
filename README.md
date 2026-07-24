# downloadak3alaya

flutter build web --pwa-strategy none

.htaccess

# --- MIME types ---
AddType video/mp4 .mp4
AddType video/webm .webm
AddType audio/mpeg .mp3
AddType font/woff2 .woff2
AddType application/wasm .wasm

# --- Enable byte-range requests ---
<IfModule mod_headers.c>
  Header set Accept-Ranges bytes
</IfModule>

# --- Never cache these (add service worker + version files) ---
<FilesMatch "^(index\.html|flutter_service_worker\.js|flutter_bootstrap\.js|version\.json|main\.dart\.js)$">
Header set Cache-Control "no-cache, no-store, must-revalidate"
Header set Pragma "no-cache"
Header set Expires "0"
</FilesMatch>

<FilesMatch "^(index\.html|main\.dart\.js|flutter_bootstrap\.js|version\.json)$">
Header set Cache-Control "no-cache, no-store, must-revalidate"
</FilesMatch>

<FilesMatch "\.(js|css|wasm|png|jpg|jpeg|woff2)$">
<IfModule mod_headers.c>
Header set Cache-Control "public, max-age=31536000, immutable" env=!nocache
</IfModule>
</FilesMatch>

<FilesMatch "^main\.dart\.js$">
Header always set Cache-Control "no-cache, no-store, must-revalidate" env=nocache
SetEnv nocache 1
</FilesMatch>


# after build
flutter clean
flutter pub get
flutter build web --pwa-strategy=none
cd build/web
HASH=$(shasum -a 256 main.dart.js | cut -c1-10)
NEW_NAME="main.${HASH}.dart.js"
mv main.dart.js "$NEW_NAME"
sed -i '' "s/main\.dart\.js/$NEW_NAME/g" flutter_bootstrap.js
echo "Built and hashed: $NEW_NAME"
cd ..
cd .. 