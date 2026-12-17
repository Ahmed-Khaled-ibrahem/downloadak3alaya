# after build
edit the version in web and pub spec

flutter clean
flutter pub get
flutter build web --release --web-content-hash --pwa-strategy none --dart-define-from-file=.env
