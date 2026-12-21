# manage_web_app

Web version of the Ajai Tiffen Center management app (dashboard, expenses, employees and salaries, credits, orders), built with Flutter for the web only.

## Run locally

```
flutter pub get
flutter run -d chrome
```

## Build for hosting

```
flutter build web --release
```

The output is in `build/web/` and can be served by any static web host.

## Notes

- Data is stored with Hive, which on the web uses the browser's IndexedDB. Data is per browser and is lost if the browser's site data is cleared.
- The mobile app lives in a separate repository.
