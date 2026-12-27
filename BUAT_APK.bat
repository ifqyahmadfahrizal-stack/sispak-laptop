@echo off
cd /d "%~dp0"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter belum terpasang di laptop ini.
  echo Pakai cara GitHub di README.md, tidak perlu memasang apa pun.
  pause
  exit /b 1
)
call flutter create --platforms=android --project-name sispak_laptop .
if errorlevel 1 goto gagal
if exist test\widget_test.dart del test\widget_test.dart
call flutter pub get
if errorlevel 1 goto gagal
call flutter build apk --release
if errorlevel 1 goto gagal
echo.
echo SELESAI. Salin app-release.apk ke HP lalu pasang.
explorer build\app\outputs\flutter-apk
pause
exit /b 0
:gagal
echo.
echo GAGAL. Foto atau screenshot pesan di atas.
pause
exit /b 1
