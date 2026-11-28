#!/var/jb/bin/sh
cat > /var/jb/usr/bin/dsh <<'WRAP'
#!/var/jb/bin/sh
. /var/mobile/Library/dsh/env.sh 2>/dev/null
export DSH_HOME=${DSH_HOME:-/var/mobile/Library/dsh}
NODE=/var/jb/usr/local/lib/dsh/node
BIN=/var/mobile/Library/dsh/app/node_modules/@deepseek-ai/dsh/lib/bin.js
SHIM=/var/mobile/Library/dsh/shim/ios-preload.cjs
if [ "$1" = "web" ]; then
  shift
  HASPORT=0
  for a in "$@"; do case "$a" in *--port*|-p) HASPORT=1;; esac; done
  set -- "$@" --host 127.0.0.1 --no-open
  [ "$HASPORT" = "0" ] && set -- "$@" --port 3082
  exec "$NODE" --jitless --max-old-space-size=768 --require "$SHIM" \
    --expose-internals --experimental-sqlite "$BIN" web "$@"
fi
exec "$NODE" --jitless --require "$SHIM" --expose-internals --experimental-sqlite "$BIN" "$@"
WRAP
chmod 755 /var/jb/usr/bin/dsh
echo "wrapper v3 已写入"
