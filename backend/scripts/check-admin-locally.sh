#!/bin/bash
# Exercises the admin merchants endpoints against the live database using a
# locally running API, so nothing about the Render environment is touched.
set -u
cd /home/sandbox/work/Food-Resturant/backend
export DATABASE_URL="$(cat /tmp/live.url)"
export JWT_SECRET='local-admin-check-secret'
export ADMIN_EMAIL='owner@madar.food'
export ADMIN_PASSWORD_HASH="$(node -e "console.log(require('bcryptjs').hashSync('verify-admin-2026',10))")"
export PORT=8099
export PUBLIC_BASE_URL='http://localhost:8099'
node src/server.js > /tmp/admin-check.log 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
for i in $(seq 1 40); do
  code=$(curl -s -m 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:8099/health)
  [ "$code" = "200" ] && break
  sleep 2
done
echo "health: $(curl -s -m 5 http://127.0.0.1:8099/health)"
B=http://127.0.0.1:8099/api
TOK=$(curl -s -m 20 -X POST "$B/admin/auth/login" -H 'content-type: application/json' \
  -d '{"email":"owner@madar.food","password":"verify-admin-2026"}' \
  | python3 -c "import json,sys;print(json.load(sys.stdin).get('data',{}).get('token',''))")
echo "token length: ${#TOK}"
echo "--- merchants page 1 (pageSize 3, sort reviews)"
curl -s -m 30 "$B/admin/merchants?pageSize=3&sort=reviews" -H "authorization: Bearer $TOK" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
print('meta',d['meta'])
for r in d['data']: print(' ',r['id'],r['name'],'|',r['status'],'|',r['reviewCount'],'reviews |',r['rating'],'|',r['governorateName'])"
echo "--- arabic search: مشويات"
curl -s -m 30 "$B/admin/merchants?q=%D9%85%D8%B4%D9%88%D9%8A%D8%A7%D8%AA&pageSize=3" -H "authorization: Bearer $TOK" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin); print('total',d['meta']['total'])
for r in d['data']: print(' ',r['name'],'|',r['cuisine'])"
echo "--- suspend demo-merchant-5"
curl -s -m 20 -X PATCH "$B/admin/merchants/demo-merchant-5" -H "authorization: Bearer $TOK" \
  -H 'content-type: application/json' -d '{"status":"suspended"}' \
  | python3 -c "import json,sys;d=json.load(sys.stdin)['data'];print(' ',d['id'],d['status'],d['suspendedAt'])"
echo "--- public payload"
curl -s -m 20 "$B/user/restaurants/demo-merchant-5" | python3 -c "
import json,sys;d=json.load(sys.stdin);d=d.get('data',d);print('  suspended:',d.get('suspended'),'| isOpen:',d.get('isOpen'))"
echo "--- customers (sort orders)"
curl -s -m 30 "$B/admin/customers?pageSize=3&sort=orders" -H "authorization: Bearer $TOK" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin);print(' meta',d['meta'])
for r in d['data']: print(' ',r['name'],'|',r['email'],'|',r['city'],'|',r['ordersCount'],'orders |',r['joinedAt'][:10])"
echo "--- stats newThisMonth from the real column"
curl -s -m 30 "$B/admin/stats" -H "authorization: Bearer $TOK" | python3 -c "
import json,sys;d=json.load(sys.stdin)['data'];print(' merchants',d['merchants']);print(' customers',d['customers'])"
echo "--- restore"
curl -s -m 20 -X PATCH "$B/admin/merchants/demo-merchant-5" -H "authorization: Bearer $TOK" \
  -H 'content-type: application/json' -d '{"status":"active"}' \
  | python3 -c "import json,sys;d=json.load(sys.stdin)['data'];print(' ',d['id'],d['status'],d['suspendedAt'])"
