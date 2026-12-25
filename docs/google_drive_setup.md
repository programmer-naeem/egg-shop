# Turning on Google Drive

Done once, by the developer, in about 15 minutes. It is free. Until then the app works fully, and a backup file can still be sent to Drive by hand with **সেটিংস → পাঠান**.

Google needs to know which app is asking. It knows an Android app by its **package name** and the **SHA-1 of the key that signed it**.

1. Open [console.cloud.google.com](https://console.cloud.google.com) and create a project, for example `egg-shop`.
2. **APIs & Services → Library**: find **Google Drive API** and enable it.
3. **Google Auth Platform** (the consent screen): choose **External**, fill in the app name and your email. Under **Data access** add the scope `https://www.googleapis.com/auth/drive.file`.
4. Under **Audience**, press **Publish app**. In testing mode Google ends the permission every 7 days, and the automatic backup would stop. `drive.file` is not a sensitive scope, so there is no review.
5. Get the SHA-1 of your signing key. For `flutter run` this is the debug key of your computer:

   ```bash
   keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android
   ```

   On Windows the file is `%USERPROFILE%\.android\debug.keystore`.
6. **Clients → Create client → Android**. Package name `com.programmernaeem.egg_shop`, and the SHA-1.
7. Repeat steps 5 and 6 for the release key ([release.md](release.md)) and for each computer you run from. On Google Play, also add the SHA-1 shown under **App integrity**.

No key or file goes into the code. Wait a few minutes, then press **সেটিংস → ড্রাইভে রাখুন** and choose an account.

## When it does not work

| You see | Check |
|---|---|
| "অনুমতি পাওয়া যায়নি", or the account window closes by itself | The SHA-1 or package name does not match the client. This is the usual cause. |
| Permission given, but the sync fails | The Drive API is not enabled in this project. |
| It asks again every week | The app is still in testing mode: step 4. |

iPhone and web need client ids of their own; the place to add them is marked in `google_auth_service.dart`.
