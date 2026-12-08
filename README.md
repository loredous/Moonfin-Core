# Moonfin custom builds

This branch only holds the CI for a personal build of [Moonfin](https://github.com/Moonfin-Client/Moonfin-Core). The code lives on other branches:

| Branch | What it is |
|---|---|
| `fork-ci` (default) | This README and `.github/workflows/build-custom.yml` |
| `custom` | My changes, as commits on top of the latest official release tag |

Every six hours the workflow checks for a new official release. When there is one, it cherry-picks the commits on `custom` that upstream `main` doesn't have onto the release tag, builds a signed Android APK and publishes it here as `custom-<version>`. If the commits don't apply, it opens an issue and stops.

Run it by hand from the Actions tab: leave the tag empty for the latest release, or tick **force** to rebuild one that's already published.

## Keeping the patches current

The workflow applies the patches to each new release by itself. When it opens an issue because they no longer apply, move them onto the new release by hand (here from 3.1.1 to 3.2.0):

```bash
git fetch upstream --tags
git rebase --onto 3.2.0 3.1.1 custom   # fix any conflicts
git push --force-with-lease fork custom
```

Then run the workflow again from the Actions tab.

## Setup

Secrets (Settings → Secrets and variables → Actions):

- `ANDROID_KEYSTORE_BASE64`: the keystore, base64-encoded
- `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`
- `ANDROID_KEYSTORE_TYPE` (optional, e.g. `PKCS12`)

Keep the keystore backed up. Every build has to be signed with the same key, or Android won't install it as an update.

Optional variables: `PATCH_BRANCH` (default `custom`) and `APP_ID_SUFFIX` (default `.custom`, appended to `org.moonfin.androidtv` so the build installs next to the official app).
