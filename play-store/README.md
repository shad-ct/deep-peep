# Deep Peep: Google Play submission kit

This folder contains the files and copy for the first Android release. The app ID is **`com.deeppeep.party`** and the version is **`1.0.0 (1)`**. Keep this ID after publishing; Google Play treats it as permanent.

For the exact **Main store listing** fields and a single folder of drag-and-drop graphics, open [main-store-listing/STORE-LISTING.md](main-store-listing/STORE-LISTING.md).

## Upload map

| Play Console field | File or text to use |
| --- | --- |
| App bundle (AAB) | `release/deep-peep-1.0.0+1.aab` |
| App icon | `assets/app-icon-512.png` |
| Feature graphic | `assets/feature-graphic-1024x500.png` |
| Phone screenshots | `assets/phone-screenshots/01-home.png` through `04-this-or-that.png`, in order |
| App name, descriptions, release notes, settings | `listing.txt` |
| App content declarations | `console-answers.md` |
| Release name, AAB, What's new | `release-fields.txt` |
| Privacy policy | Publish `privacy/index.html` as a public HTTPS web page; enter its **live URL**, not the local file path |

Only the AAB and graphic files are uploaded as files. The text in `listing.txt` is pasted into fields in Play Console. There is no need to upload the source project, signing key, or this README.

## Finish before submitting

1. **Publish the privacy page.** The `privacy-policy` branch has been pushed to `shad-ct/deep-peep` with the policy as its root `index.html`. In repository **Settings → Pages**, choose **Deploy from a branch**, branch **`privacy-policy`**, folder **`/(root)`**, then Save. Once `https://shad-ct.github.io/deep-peep/` opens the policy publicly, paste that URL into Play Console. It was still returning 404 before changing the Pages source. The app also shows the policy text in its Home screen.
2. **Back up the upload key privately.** `android/upload-key.jks` and `android/key.properties` were created for this release and are ignored by Git. Store secure copies outside this repository. Keep the password file with the key. These files are for future releases and must never go into Play Console or a public repository. Enroll in Play App Signing when prompted.
3. **Review the content declarations.** This app has personal and romantic prompts, and a Never Have I Ever question mentions drunk texting. Use the actual IARC content rating questionnaire; do not guess a rating. Confirm target audience as adults and answer according to the app build you upload.
4. **Test the AAB** on a real Android phone or an internal test track. Open each game mode, switch English/Malayalam, save a favorite, and check the privacy dialog. The screenshots in this kit came from the same Flutter UI in a phone-sized Chrome viewport; a final Android phone check is still important.

## Play Console sequence

1. Create an app named **Deep Peep**, choose **Game**, **Free**, and default language **English (United States)**.
2. In **Store presence → Main store listing**, paste the app name, short description and full description from `listing.txt`. Upload the icon, feature graphic and four phone screenshots from the upload map.
3. In **Store settings**, choose **Casual** and enter `adeldevs87@gmail.com` as the support email. The website in `listing.txt` is optional.
4. In **Policy and programs → App content**, enter the live privacy policy URL. For **App access**, choose that all functionality is available without special access. For **Ads**, answer **No**. Complete **Target audience**, **Content ratings**, **Data safety**, and any other declarations Play Console asks for.
5. For **Data safety**, this build stores favorites, hidden question IDs and language locally and has no account, ads, analytics or developer server. It does not send those values to the developer. The user can explicitly share question text to another app, and a GitHub link opens externally. Check Play's current definitions of collection and sharing while answering; inspect the final AAB and update the answers if SDKs or features change.
6. In **Testing → Internal testing**, create a release. Use the exact release name, AAB, and tagged **What's new** text in `release-fields.txt`. Test before promoting the same build. If your personal developer account was created after 13 November 2023, Google currently requires a closed test with at least 12 opted-in testers for 14 continuous days before production access.
7. Complete every Play Console dashboard item, choose the countries/regions you want, then submit for review. Google may ask for account-specific verification, developer identity, or more information that only the account owner can supply.

## If the tester page shows `com.deeppeep.party`, no icon, or “Unrated”

An internal test can show a temporary package-name listing before the app's first review. Check **Grow users → Store presence → Main store listing** and upload the icon, feature graphic, screenshots, app name, and descriptions from this folder. In **Policy and programs → App content**, complete the **Content ratings** questionnaire and **Data safety** declaration, plus the live privacy policy URL. Then check **Publishing overview** for changes ready to send for review. Play's temporary listing can remain for a while after a first internal upload; use the Console status to track review rather than treating the test page as the final public listing.

## Future updates

Increase the `version:` in `pubspec.yaml` (for example, `1.0.1+2`), keep the same package ID and upload key, then run:

```sh
flutter pub get
flutter build appbundle --release
```

The new AAB appears at `build/app/outputs/bundle/release/app-release.aab` or the path printed by Flutter. Never replace or publish the keystore and passwords.

## References

- [Google Play store listing fields and limits](https://support.google.com/googleplay/android-developer/answer/9859152)
- [Google Play graphic asset specifications](https://support.google.com/googleplay/android-developer/answer/9866151)
- [Google Play target API level requirements](https://support.google.com/googleplay/android-developer/answer/11926878)
- [Google Play privacy policy requirements](https://support.google.com/googleplay/android-developer/answer/9859455)
- [Google Play testing requirement for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Google Play release name and What's new fields](https://support.google.com/googleplay/android-developer/answer/9859348)
- [Flutter Android release signing and app bundles](https://docs.flutter.dev/deployment/android)
