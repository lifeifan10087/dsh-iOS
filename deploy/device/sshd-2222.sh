#!/var/jb/bin/sh
export PATH=/var/jb/usr/bin:/usr/bin:/bin
mkdir -p /var/run
/var/jb/usr/sbin/sshd -p 2222 -o PidFile=/var/run/sshd2222.pid 2>&1 | tail -3
sleep 1
ps -A -o args 2>/dev/null | grep "[s]shd -p 2222" | head -1
