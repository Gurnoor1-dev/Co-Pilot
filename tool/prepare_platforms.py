from pathlib import Path

manifest = Path("android/app/src/main/AndroidManifest.xml")
if manifest.exists():
    source = manifest.read_text()
    permission = '<uses-permission android:name="android.permission.INTERNET" />'
    if permission not in source:
        source = source.replace("<application", f"    {permission}\\n    <application", 1)
    source = source.replace('android:label="co_pilot"', 'android:label="Co-Pilot"')
    manifest.write_text(source)

plist = Path("ios/Runner/Info.plist")
if plist.exists():
    source = plist.read_text()
    marker = "<dict>"
    if "<key>NSLocalNetworkUsageDescription</key>" not in source:
        entry = '    <key>NSLocalNetworkUsageDescription</key>\\n    <string>Co-Pilot connects to Infinite Flight on this device or local network.</string>\\n'
        source = source.replace(marker, marker + "\\n" + entry, 1)
    if "<key>CFBundleDisplayName</key>" not in source:
        display = '    <key>CFBundleDisplayName</key>\\n    <string>Co-Pilot</string>\\n'
        source = source.replace(marker, marker + "\\n" + display, 1)
    plist.write_text(source)
