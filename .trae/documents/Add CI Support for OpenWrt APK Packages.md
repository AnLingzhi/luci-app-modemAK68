I will modify the GitHub Actions workflow `.github/workflows/build.yml` to support building `.apk` packages for your OpenWrt SNAPSHOT system.

### Summary of Changes

1.  **Add `build-apk` Job**:
    -   Create a new build job specifically for OpenWrt SNAPSHOT (master branch).
    -   Configure it to target the `armsr/armv8` platform (matches your device).
    -   Enable `CONFIG_USE_APK=y` to generate `.apk` packages instead of `.ipk`.
    -   This job will run in parallel with the existing `build` job (which I will rename to `build-ipk` for clarity), ensuring we still support older OpenWrt versions.

2.  **Update `release` Job**:
    -   Modify the release step to collect artifacts from both `build-ipk` and `build-apk` jobs.
    -   Publish both `.ipk` and `.apk` files in the GitHub release.

### Technical Details

-   **Target Branch**: `master` (for SNAPSHOT).
-   **Target System**: `armsr/armv8` (Generic).
-   **Package Manager**: `apk` (via `CONFIG_USE_APK=y`).
-   **Artifacts**: `*.apk` files will be uploaded alongside `*.ipk`.

This ensures you can download the correct `.apk` file for your system from the Releases page.
