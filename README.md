# Parsagram (Phase 2)

Set `JWT_SECRET` in `.env` (32+ random characters) as well as the database password.

## Cloud APK
Push this folder to a GitHub repository (as its root). Actions > build runs the tests and uploads `parsagram-debug-apk`. It targets `http://10.0.2.2:8000`, so it works on an emulator only; for a phone use `flutter run` with `API_URL` as below.

## Windows setup
Install Docker Desktop (WSL 2 backend), Git, the Flutter SDK and Android Studio (with an emulator). Then run `flutter doctor` and `flutter doctor --android-licenses`.

### Backend (PowerShell, project folder)
    Copy-Item .env.example .env
    notepad .env        # set POSTGRES_PASSWORD: letters and digits only
    docker compose up --build -d
    curl.exe http://localhost:8000/health/ready
    docker compose run --rm api pytest
Logs: `docker compose logs api`. Stop: `docker compose down`.
The database keeps the first password; `docker compose down -v` resets it and DELETES data.

### Back up first
In the project folder, before running any Flutter command:

    git init
    git add .
    git commit -m "Phase 1 baseline"

If Git asks who you are, set `git config user.name` and `user.email`, then commit again. Without Git, copy the whole folder.

### Android setup (once)
    cd mobile
    powershell -ExecutionPolicy Bypass -File .\setup_android.ps1
    git status
    flutter pub get
    flutter analyze
    flutter test
The script runs `flutter create` without `--overwrite`, so existing files are kept, adds the INTERNET permission to the main manifest, and sets the application ID. Check `git status` / `git diff` afterwards.

### Application ID
The ID is `com.parsagram.messenger` (organization `com.parsagram`). Always generate Android files with `setup_android.ps1`, not plain `flutter create`. Commit the generated `android/` folder so the ID is preserved; `flutter test` fails if it changes. Never change it after publishing: Android would treat the build as a different app.

    git add android
    git commit -m "Add Android project"

### Emulator
    flutter run
`10.0.2.2` is the emulator's address for your PC.

### Physical device (USB, recommended)
Enable Developer options and USB debugging, connect, and accept the prompt.

    adb reverse tcp:8000 tcp:8000
    flutter run --dart-define=API_URL=http://127.0.0.1:8000
Run `adb reverse` again after reconnecting. If `adb` is not found, it is in `%LOCALAPPDATA%\Android\Sdk\platform-tools`.

### Physical device (Wi-Fi)
Put both on the same private network, find the PC's IPv4 address with `ipconfig`, allow inbound TCP 8000 on the Private profile in Windows Firewall, then:

    flutter run --dart-define=API_URL=http://<PC-IP>:8000

### Release builds
These require an HTTPS `API_URL` (`--dart-define=API_URL=https://your-domain`). No HTTPS server is configured yet.
