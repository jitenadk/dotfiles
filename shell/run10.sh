PRE='python3 - <<"P"
import pathlib
p=pathlib.Path("dot/shell/panels/Lock.qml"); s=p.read_text()
a="        onResponseRequiredChanged: if (responseRequired) respond(root.password)"
b="        onResponseRequiredChanged: if (responseRequired) { console.warn(\"PAMTEST asked:\", message); abort(); }"
assert s.count(a)==1; p.write_text(s.replace(a,b))
P'
. /tmp/claude-1000/s/299217076736/scratchpad/nested/setup.sh
grep -q 'PAMTEST' dot/shell/panels/Lock.qml || { echo "STOP: test patch missing"; exit 1; }
ipc lock lock; check "locks" 'ipc lock isLocked' true
key "notsent"; key -k Return; sleep 2; shot p1
echo "log:"; sed 's/\x1b\[[0-9;]*m//g' shell.log | grep -E 'PAMTEST|PAM|pam' | tail -5
pkill -f "qs -p $T/dot/shell" ; sleep 0.5
