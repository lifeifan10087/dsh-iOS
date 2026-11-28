#!/var/jb/bin/sh
set -e
export PATH=/var/jb/usr/bin:/usr/bin:/bin
APP=$(ls -d /var/containers/Bundle/Application/*/Runner.app 2>/dev/null | head -1)
E=/var/mobile/Library/dsh/tmp/ent.plist
TMP=/var/mobile/Library/dsh/tmp/newapp-deploy
rm -rf "$TMP" && mkdir -p "$TMP" && cd "$TMP"
tar xzf /var/mobile/Library/dsh/tmp/flow-app.tar.gz
killall -9 Runner 2>/dev/null || true
rm -rf "$APP"; cp -a "$TMP/Payload/Runner.app" "$APP"
find "$APP" -type d -exec chmod 755 {} \;
find "$APP" -type f -exec chmod 644 {} \;
for fw in "$APP"/Frameworks/*.framework; do n=$(basename "$fw" .framework); [ -f "$fw/$n" ] && chmod 755 "$fw/$n" && /var/jb/usr/bin/ldid -S"$E" "$fw/$n"; done
for dyl in "$APP"/Frameworks/*.dylib; do [ -f "$dyl" ] && chmod 755 "$dyl" && /var/jb/usr/bin/ldid -S"$E" "$dyl"; done
chmod 755 "$APP/Runner"; /var/jb/usr/bin/ldid -S"$E" "$APP/Runner"
chown -R _installd:_installd "$APP" 2>/dev/null || true
/var/jb/usr/bin/uicache -p "$APP" >/dev/null 2>&1 || true
echo "部署完成（带 entitlements）"
