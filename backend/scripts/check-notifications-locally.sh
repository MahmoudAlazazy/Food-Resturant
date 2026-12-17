#!/bin/bash
# Drives the notification path against the live database with a locally running
# API, so nothing about the owner's password or the Render environment is touched.
set -u
cd /home/sandbox/work/Food-Resturant/backend
export DATABASE_URL="$(cat /tmp/live.url)"
export JWT_SECRET='local-notify-check-secret'
export ADMIN_EMAIL='owner@madar.food'
export ADMIN_PASSWORD_HASH="$(node -e "console.log(require('bcryptjs').hashSync('verify-notify-2026',10))")"
export PORT=8098
export PUBLIC_BASE_URL='http://localhost:8098'
node src/server.js > /tmp/notify-check.log 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
for i in $(seq 1 40); do
  code=$(curl -s -m 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:8098/health)
  [ "$code" = "200" ] && break
  sleep 2
done
B=http://127.0.0.1:8098/api
TOK=$(curl -s -m 20 -X POST "$B/admin/auth/login" -H 'content-type: application/json' \
  -d '{"email":"owner@madar.food","password":"verify-notify-2026"}' \
  | python3 -c "import json,sys;print(json.load(sys.stdin).get('data',{}).get('token',''))")
echo "admin token length: ${#TOK}"

echo "--- a real customer signs in"
CT=$(curl -s -m 20 -X POST "$B/auth/login" -H 'content-type: application/json' \
  -d '{"email":"demo1@madar.test","password":"MadarFood2026!"}' \
  | python3 -c "import json,sys;print(json.load(sys.stdin).get('data',{}).get('token',''))")
echo "customer token length: ${#CT}"

echo "--- the owner messages that customer"
curl -s -m 20 -X POST "$B/admin/messages" -H "authorization: Bearer $TOK" -H 'content-type: application/json' \
  -d '{"recipientType":"user","recipientId":"demo-user-1","title":"طلبك في الطريق","body":"السائق على بعد ٥ دقائق\nشكراً لطلبك من مادار"}' \
  | python3 -c "import json,sys;d=json.load(sys.stdin);n=d.get('data',{});print('  stored',n.get('id'),'|',n.get('title'),'| deliveredPushAt',n.get('deliveredPushAt'))"

echo "--- the customer's bell"
curl -s -m 20 "$B/user/notifications" -H "authorization: Bearer $CT" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
print('  unread',d['meta']['unreadCount'],'total',d['meta']['total'])
for n in d['data'][:2]: print('  ',n['title'],'|',repr(n['body'])[:60],'| readAt',n['readAt'])
print('  ID',d['data'][0]['id'] if d['data'] else 'none')" > /tmp/bell.txt; cat /tmp/bell.txt
NID=$(grep '  ID' /tmp/bell.txt | awk '{print $2}')

echo "--- mark it read"
curl -s -m 20 -X POST "$B/user/notifications/$NID/read" -H "authorization: Bearer $CT" \
  | python3 -c "import json,sys;print('  ',json.load(sys.stdin).get('data'))"
curl -s -m 20 "$B/user/notifications" -H "authorization: Bearer $CT" \
  | python3 -c "import json,sys;d=json.load(sys.stdin);print('  unread now',d['meta']['unreadCount'])"

echo "--- the owner messages a real merchant"
curl -s -m 20 -X POST "$B/admin/messages" -H "authorization: Bearer $TOK" -H 'content-type: application/json' \
  -d '{"recipientType":"merchant","recipientId":"demo-merchant-7","title":"تنبيه للمحل","body":"راجع قائمة العصائر قبل المساء"}' \
  | python3 -c "import json,sys;print('  stored',json.load(sys.stdin).get('data',{}).get('id'))"

echo "--- a push subscription is recorded once per endpoint"
curl -s -m 20 -X POST "$B/user/push/subscriptions" -H "authorization: Bearer $CT" -H 'content-type: application/json' \
  -d '{"endpoint":"https://push.example.invalid/abc","keys":{"p256dh":"BPfake","auth":"authfake"},"userAgent":"check"}' \
  | python3 -c "import json,sys;print('  ',json.load(sys.stdin).get('data'))"
curl -s -m 20 -X POST "$B/user/push/subscriptions" -H "authorization: Bearer $CT" -H 'content-type: application/json' \
  -d '{"endpoint":"https://push.example.invalid/abc","keys":{"p256dh":"BPfake","auth":"authfake"},"userAgent":"check"}' \
  | python3 -c "import json,sys;print('  again:',json.load(sys.stdin).get('data'))"

echo "--- a message with a dead push endpoint must still be stored and listed"
curl -s -m 20 -X POST "$B/admin/messages" -H "authorization: Bearer $TOK" -H 'content-type: application/json' \
  -d '{"recipientType":"user","recipientId":"demo-user-1","title":"بعد محاولة الدفع","body":"يجب أن تصل هذه في التطبيق"}' \
  | python3 -c "import json,sys;d=json.load(sys.stdin);print('  stored',d.get('data',{}).get('id'))"
sleep 3
curl -s -m 20 "$B/user/notifications" -H "authorization: Bearer $CT" \
  | python3 -c "import json,sys;d=json.load(sys.stdin);print('  bell total',d['meta']['total'],'unread',d['meta']['unreadCount'])"

echo "--- the dead subscription is gone from the store"
node -e "
const {store}=require('./src/repositories/store');
const rows=store.pushSubscriptions.filter(r=>r.endpoint==='https://push.example.invalid/abc');
console.log('  rows for that endpoint:', rows.length);
"
