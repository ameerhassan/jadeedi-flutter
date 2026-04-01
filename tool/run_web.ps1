$ErrorActionPreference = "Stop"

$flutter = "D:\Android\FlutterSDK\bin\flutter.bat"
$dart = "D:\Android\FlutterSDK\bin\dart.bat"

& $flutter config --no-analytics
& $flutter pub get
& $flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080

