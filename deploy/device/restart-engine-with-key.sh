#!/var/jb/bin/sh
export PATH=/var/jb/usr/bin:/usr/bin:/bin
PID=$(ps -A -o pid,args 2>/dev/null | grep "[b]in.js web" | head -1 | cut -d" " -f1)
[ -n "$PID" ] && kill -9 "$PID" 2>/dev/null
sleep 2
. /var/mobile/Library/dsh/env.sh
echo "密钥长度: ${#DEEPSEEK_API_KEY}"
cd /var/mobile/Library/dsh/app
nohup /var/jb/usr/local/lib/dsh/node --jitless --max-old-space-size=1024 \
  --require /var/mobile/Library/dsh/shim/ios-preload.cjs \
  --expose-internals --experimental-sqlite \
  /var/mobile/Library/dsh/app/node_modules/@deepseek-ai/dsh/lib/bin.js web \
  --host 127.0.0.1 --port 3080 --no-open \
  >>/var/mobile/Library/Logs/dsh-engine.log 2>&1 &
sleep 14
grep -o "http://127.0.0.1:3080/?token=[A-Za-z0-9_-]*" /var/mobile/Library/Logs/dsh-engine.log | tail -1 > /var/mobile/Library/dsh/.web-url
cat /var/mobile/Library/dsh/.web-url
