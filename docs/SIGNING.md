# Android APK signing
Alpha 0.9 establishes a persistent owner key. Public SHA-256 certificate fingerprint:
`c83c217a1f4e5a4d861c714b4d5f0a4af1429b5eef528d7288f8298111211a13`.

The private PKCS#12 and random password are not stored in GitHub. The owner has approved a private Library recovery archive. Never publish or share its contents. Secure a second owner-controlled backup before commercial release. The CI artifact is provisionally debug-signed, not the owner-distributed final APK. Use Android SDK apksigner to replace that signature locally with the owner key, then verify both the signature and the public fingerprint. Do not use a new key for future updates. Preserve application ID and increment version code. Alpha 0.8 and earlier used a different key, so their installation may need removal (which deletes app data). This is a test APK, not a Play Store release.

Alpha 0.9.1 (versionCode 10) reuses the same owner key and package com.dontopen.horror. It must install over the owner-signed Alpha 0.9; Android preserves local data for matching signatures and package. If the installed app is an older provisional build with an unrelated key, installation may still require uninstalling it. The private recovery archive has not been regenerated.
