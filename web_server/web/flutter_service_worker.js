'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"flutter_bootstrap.js": "20c3f7c7a54cd2a8cf7008952e46d588",
"version.json": "6fb96a9501bb1b4922f2aa64f9325d25",
"index.html": "26c910adc8313d4ea7a4630a9923f123",
"/": "26c910adc8313d4ea7a4630a9923f123",
"main.dart.js": "a298849d97112b651770b65ba5255463",
"flutter.js": "24bc71911b75b5f8135c949e27a2984e",
"favicon.png": "1bb3af400903d57a934c3518097bf1c8",
"icons/Icon-192.png": "de1b92781cbdb23dbb8454fec1558df0",
"icons/Icon-maskable-192.png": "de1b92781cbdb23dbb8454fec1558df0",
"icons/Icon-maskable-512.png": "8dce1b94a7c53f4ba09f9ed01364e34c",
"icons/Icon-512.png": "8dce1b94a7c53f4ba09f9ed01364e34c",
"manifest.json": "67157908deac167b689a320e3d2a47da",
"assets/NOTICES": "777e1ed3996745a55d9b45146fb89bd8",
"assets/FontManifest.json": "77332adf0ff5f85406b03091a6f78a08",
"assets/AssetManifest.bin.json": "7afacfd2a018a6d97dd0eee443fdf10f",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/packages/iconsax_flutter/fonts/FlutterIconsax.ttf": "6ebc7bc5b74956596611c6774d8beb5b",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/shaders/stretch_effect.frag": "40d68efbbf360632f614c731219e95f0",
"assets/AssetManifest.bin": "d762a4a22823b3ae1a9653cea8fad75e",
"assets/fonts/MaterialIcons-Regular.otf": "976abdb927d3e835c7b8abb18e84f6a5",
"assets/assets/svg/adventure.svg": "def956d30534cfd27433ed871d7889f3",
"assets/assets/svg/comedy.svg": "f54ede757b7cb8e139bf764c9fab1e8b",
"assets/assets/svg/turkish-series.svg": "a0df9d926cdd467d5d990ef866254cd8",
"assets/assets/svg/mystery.svg": "64be8d38539b108c2aee3fef89c39815",
"assets/assets/svg/translated1.svg": "20fe58981cd2256a044e054f6216c34f",
"assets/assets/svg/medical.svg": "4b10d3183e5a79acdda8c243ea8747be",
"assets/assets/svg/action.svg": "60db16bfbc0049d894bb8b8b5d7465c4",
"assets/assets/svg/exci.svg": "c0c8cdebbbe105e4f74c47ef4332c8aa",
"assets/assets/svg/translate2.svg": "14519b739cb81459027c030b0c93f531",
"assets/assets/svg/arabic-series.svg": "a8b0d0da866eddb71b278226b6ee0cbb",
"assets/assets/svg/survival.svg": "a49ea6b4aec33640329ad80c1d180c02",
"assets/assets/svg/war.svg": "cff82169316faa0b7a09c76b15929322",
"assets/assets/svg/arabic-movies.svg": "44ffb2da6f2928771083f7f0c3f3bd33",
"assets/assets/svg/crime.svg": "e8281ac9e190058418a90e3cfb7fb4c0",
"assets/assets/svg/horror.svg": "b9900a8d9c5635bed71f4ae9cf8063a6",
"assets/assets/svg/theater.svg": "0bcea8bf679c7737395e477eedc8351b",
"assets/assets/svg/facebook.svg": "f70ee8651ac8bc0ff12268c0bb555d11",
"assets/assets/svg/whatsapp.svg": "acfe02ac1df0dc214f18125047fab467",
"assets/assets/svg/hindi-movies.svg": "f201ac77ba520930c6353bd771a1099d",
"assets/assets/svg/collections.svg": "8df561dfe460396f49f4d1dbee790e9c",
"assets/assets/svg/fantazy.svg": "63b676d3d55ce45424a170b832eae4b7",
"assets/assets/svg/english-series.svg": "e41f195070c1188f5eb47aab1f438220",
"assets/assets/svg/english-movies.svg": "ffbf8d95041d362ed928e85709168b6b",
"assets/assets/svg/cartoon.svg": "7f7fe9a573440de9aa7dc32030af0888",
"assets/assets/svg/prison.svg": "65f034a2246a3c603f0fcedf22e7c676",
"assets/assets/svg/fantasy2.svg": "59f7f9a78ecfc2232f0f3f7b788ee5b4",
"assets/assets/svg/drama.svg": "a5f64474602f8903705976741e8baf8a",
"assets/assets/svg/romance.svg": "4c3155bd8e70cd89fd8b429d3d76ae5b",
"assets/assets/video/4.mp4": "a30b9c7b0c9a2f5949aa44add2a4f7d2",
"assets/assets/video/5.mp4": "c41107ec97c1a9ce97a6523b2d0a9571",
"assets/assets/video/1.mp4": "c4ce2840c8ec46bb5dbe63ded6d74441",
"assets/assets/video/2.mp4": "19e0044dbd6e4eac82452196629756a8",
"assets/assets/video/3.mp4": "d2300b4827c84d252c20b4b8e2230c61",
"assets/assets/images/delivery.png": "2471e3aeac94e47f55caade093069337",
"assets/assets/images/logo.png": "12993205fc83a7caacbe202a9763b8e6",
"assets/assets/images/profile.png": "e0c4b908ba299142f3f9b853de1becd5",
"assets/assets/fonts/DMSans-Regular.ttf": "74f9bb7405caec741a24db735b2c5733",
"assets/assets/fonts/DMSans-Medium.ttf": "7da0c1626a365ce0164d2ae4ebb0573b",
"assets/assets/fonts/DMSans-Bold.ttf": "7a6c1a2c6196d4d0e617b57adb997b3b",
"assets/assets/fonts/BebasNeue-Regular.ttf": "b2b293064f557c41411aac04d6f6710d",
"assets/assets/fonts/DMSans-SemiBold.ttf": "b68921520b1d885dd7f854427cde3e82",
"assets/assets/fonts/NotoSansArabic-Regular.ttf": "9229e3a94780adf621b5af76dd8d714c",
"assets/assets/translations/en.json": "601d68ea2fbc4892abe6f9df5055d108",
"assets/assets/translations/ar.json": "9a827901cd39756b37df987629bd9c20",
"canvaskit/skwasm.js": "8060d46e9a4901ca9991edd3a26be4f0",
"canvaskit/skwasm_heavy.js": "740d43a6b8240ef9e23eed8c48840da4",
"canvaskit/skwasm.js.symbols": "3a4aadf4e8141f284bd524976b1d6bdc",
"canvaskit/canvaskit.js.symbols": "a3c9f77715b642d0437d9c275caba91e",
"canvaskit/skwasm_heavy.js.symbols": "0755b4fb399918388d71b59ad390b055",
"canvaskit/skwasm.wasm": "7e5f3afdd3b0747a1fd4517cea239898",
"canvaskit/chromium/canvaskit.js.symbols": "e2d09f0e434bc118bf67dae526737d07",
"canvaskit/chromium/canvaskit.js": "a80c765aaa8af8645c9fb1aae53f9abf",
"canvaskit/chromium/canvaskit.wasm": "a726e3f75a84fcdf495a15817c63a35d",
"canvaskit/canvaskit.js": "8331fe38e66b3a898c4f37648aaf7ee2",
"canvaskit/canvaskit.wasm": "9b6a7830bf26959b200594729d73538e",
"canvaskit/skwasm_heavy.wasm": "b0be7910760d205ea4e011458df6ee01"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
