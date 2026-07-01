# Facebook + Firebase Setup

Use these values in Facebook Developers for this Flutter project.

## Android

- Package name: `com.example.mad`
- Class name: `com.example.mad.MainActivity`
- Debug key hash: `uB1l3NrRJwHHypwXEf00Ehgl57g=`

## Firebase Facebook Provider

- Connected project id: `beltei-mobile-project`
- OAuth redirect URI: `https://beltei-mobile-project.firebaseapp.com/__/auth/handler`

## Files To Fill After Creating The Facebook App

Update `lib/firebase_options.dart` with the Firebase web/android app values.

Update `android/app/src/main/res/values/strings.xml`:

```xml
<string name="facebook_app_id">YOUR_FACEBOOK_APP_ID</string>
<string name="fb_login_protocol_scheme">fbYOUR_FACEBOOK_APP_ID</string>
<string name="facebook_client_token">YOUR_FACEBOOK_CLIENT_TOKEN</string>
```

The Facebook App Secret goes only in Firebase Console:
Authentication -> Sign-in method -> Facebook.

## Facebook Developers Values

In Facebook Developers, create/select the app, then add Facebook Login.

- Android package name: `com.example.mad`
- Android class name: `com.example.mad.MainActivity`
- Android debug key hash: `uB1l3NrRJwHHypwXEf00Ehgl57g=`
- Valid OAuth redirect URI: `https://beltei-mobile-project.firebaseapp.com/__/auth/handler`

After the Facebook app is created, copy:

- App ID -> `facebook_app_id`
- Client Token -> `facebook_client_token`
- App Secret -> Firebase Console only, not in Flutter source code
