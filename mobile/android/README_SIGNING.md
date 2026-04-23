Android release signing is configured to use local environment variables only:

- `MYEDU_UPLOAD_STORE_FILE`
- `MYEDU_UPLOAD_STORE_PASSWORD`
- `MYEDU_UPLOAD_KEY_ALIAS`
- `MYEDU_UPLOAD_KEY_PASSWORD`

Setup steps:

1. Create or obtain the release keystore on the local machine or in CI secret storage.
2. Export the four `MYEDU_UPLOAD_*` variables in the shell that runs the build.
3. Keep the keystore file and all passwords out of the repository.
4. Build with:
   - `flutter build apk --release --dart-define=API_BASE_URL=https://your-api-domain/api`

If release signing values are missing, Gradle fails the release build instead of falling back to debug signing or a tracked workspace secret.
