import os, re

def patch(path, fn):
    if not os.path.exists(path):
        return
    with open(path, encoding="utf-8") as f:
        s = f.read()
    n = fn(s)
    if n != s:
        with open(path, "w", encoding="utf-8") as f:
            f.write(n)

def manifest(s):
    if "android.permission.INTERNET" not in s:
        s = re.sub(r"(<manifest[^>]*>)", r'\1\n    <uses-permission android:name="android.permission.INTERNET"/>', s, count=1)
    s = re.sub(r'android:label="[^"]*"', 'android:label="سَكينة"', s, count=1)
    return s

def plist(s):
    s = re.sub(r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)", r"\1سَكينة\2", s)
    return s

patch("android/app/src/main/AndroidManifest.xml", manifest)
patch("ios/Runner/Info.plist", plist)
print("platform patch done")
