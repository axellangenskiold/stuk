# STUK remote access

Project: `stuk-f94a0`, Firestore database `(default)`.

Both version 1.1 downloads register an installation on first launch, enabled automatically. Each installation stores a random UUID locally and creates `installations/{UUID}` with `disabled: false`, platform, bundle ID, app version, creation time, and last-seen time. The `name` field shows the entered profile name (including when host mode is on). Name edits sync after a short typing pause, with retries on subsequent access checks. Android reports its fixed profile name. Records contain no personal number, password, or administrator credential.

The app must verify access with the server before opening and whenever it returns to the foreground. It rechecks every 30 seconds while active. The iPhone app also listens for live access changes. Failed verification blocks the interface and offers retry; cached data alone cannot unlock it. The existing `users/{personNumber}.disabled` switches remain effective as well. If a previously registered installation record is deleted, the app blocks rather than creating a new enabled record.

## Disable or enable an installation

Open [Firestore installations](https://console.firebase.google.com/project/stuk-f94a0/firestore/data/~2Finstallations). Change its Boolean `disabled` field to `true` to block it, or `false` to enable it. The installation ID appears in the app's settings and on its blocked screen. Clients cannot change this flag, delete an installation, or list the collection.

Alternatively, from the repository root:

```sh
gcloud auth login axel@langenskiold.se
python3 backend/manage_access.py list
python3 backend/manage_access.py disable INSTALLATION_UUID
python3 backend/manage_access.py enable INSTALLATION_UUID
```

The script uses the administrator's local gcloud login and explicitly targets this project's API. It does not change the default gcloud project or store its access token in the repository or app.

## Deployment and verification

```sh
python3 backend/manage_access.py deploy
python3 backend/manage_access.py verify
```

Deploy validates and publishes `firestore.rules`, keeping the previous release reference in a temporary backup JSON. Verify uses a temporary installation to check registration, admin disable/enable, client write restrictions, and heartbeat preservation; it removes its test records afterward.

This controls the updated downloads. Previously distributed offline Android builds must be replaced with version 1.1; their installed code cannot be changed through GCP. The installation ID identifies an installation, not an authenticated person. A fresh install with cleared local data creates a new automatically enabled record.

## Background logo

`stuk/Assets.xcassets/stuk_background.imageset/stuk.png` was edited with the built-in imagegen tool using the original gray wordmark. Prompt: “Delete only the dot and CO suffix to the right of STUK. Preserve the existing STUK letterforms, font, gray color, weight, tracking, and charcoal background. Crop to STUK with small margins; no redesign or extra text.” The generated image was cropped to its logo area for the app. Both platforms use it for the moving background.
