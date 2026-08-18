# downloadak3alaya



# after build
edit the version in web and pub spec
flutter clean
flutter pub get
flutter build web --release --pwa-strategy none
cd build/web
HASH=$(shasum -a 256 main.dart.js | cut -c1-10)
NEW_NAME="main.${HASH}.dart.js"
mv main.dart.js "$NEW_NAME"
sed -i '' "s/main\.dart\.js/$NEW_NAME/g" flutter_bootstrap.js
echo "Built and hashed: $NEW_NAME"
cd ..
cd ..