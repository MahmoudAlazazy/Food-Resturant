# نقل الباك اند من Render لسيرفر Hostinger (VPS)

دليل للقراءة بعد شهر، من غير أي ذاكرة للي حصل. كل الأوامر جاهزة للنسخ، بس بدّل القيم اللي بين `<>`.

**المهلة:** الداتابيز على Render خطة Free، وبتتمسح في **14 يناير 2027**. لازم تنقل قبل التاريخ ده. لو عدّى التاريخ، البيانات بتتمسح خلاص (فيه مهلة 14 يوم بعدها لو رقّيت لخطة مدفوعة).

**فكرة مهمة:** الباك اند مش مربوط بـRender ولا بـSupabase ولا بأي حاجة. كل اللي بيميز السيرفر هو متغير واحد: `DATABASE_URL`. لما تغيّره وترفع الكود من تاني، الباك اند بيشتغل على أي Postgres في أي مكان، وبيعمل الجداول بنفسه لو الداتابيز فاضية.

---

## ١) اللي هتحتاجه

- سيرفر Hostinger VPS عليه Ubuntu 22.04 أو 24.04، ودخول بـ`ssh` كـroot أو مستخدم عنده sudo.
- دومين أو صب-دومين للـAPI، مثال `api.example.com`، وDNS بيشاور على IP السيرفر.
- الاتنين دول من لوحة Render:
  - `External Database URL` بتاع الداتابيز `madar_food` (من صفحة الداتابيز → Connect → External).
  - `DATABASE_URL` الحالي بتاع السيرفس (مش محتاجه في النقل، بس عشان تعرف القيمة القديمة لو حبيت ترجع).

---

## ٢) خد نسخة من البيانات (قبل أي حاجة)

على أي جهاز عليه `pg_dump` **نسخة 18** (السيرفر على PostgreSQL 18، و`pg_dump` الأقدم منه مش هيقدر ياخد نسخة منه):

```bash
# لو مش عندك pg_dump 18:
docker run --rm -v "$PWD":/dump postgres:18 \
  pg_dump "postgresql://<USER>:<PASSWORD>@<HOST>:5432/madar_food?sslmode=require" \
  -Fc -f /dump/madar_food.dump
```

أو لو عندك `pg_dump` 18 مثبّت:

```bash
pg_dump "postgresql://<USER>:<PASSWORD>@<HOST>:5432/madar_food?sslmode=require" \
  -Fc -f madar_food.dump
```

- `-Fc` = صيغة مضغوطة، ودي اللي `pg_restore` بيقراها.
- اتأكد إن حجم الملف منطقي (مش صفر):

```bash
ls -lh madar_food.dump
```

انسخ الملف على السيرفر:

```bash
scp madar_food.dump <USER>@<SERVER_IP>:/root/
```

---

## ٣) جهّز Postgres على السيرفر

```bash
apt update && apt install -y postgresql postgresql-contrib
systemctl enable --now postgresql
```

اعمل المستخدم والداتابيز (بدّل الباسورد بباسورد طويل عشوائي، واحفظه في مكان آمن):

```bash
sudo -u postgres psql <<'SQL'
create role madar with login password '<STRONG_PASSWORD>';
create database madar_food with owner madar encoding 'UTF8' template template0;
SQL
```

رجّع النسخة:

```bash
pg_restore --no-owner --no-privileges -d "postgresql://madar:<STRONG_PASSWORD>@127.0.0.1:5432/madar_food" /root/madar_food.dump
```

- `--no-owner` و`--no-privileges` مقصودين: الجداول كانت ملك المستخدم القديم على Render، وبنخليها ملك `madar` على السيرفر الجديد.
- لو ظهرت رسائل `already exists`، يبقى الداتابيز مش فاضية؛ امسحها واعملها من الأول:
  `sudo -u postgres dropdb madar_food && sudo -u postgres createdb -O madar madar_food` وبعدين رجّع النسخة.

اتأكد إن الجداول وصلت:

```bash
psql "postgresql://madar:<STRONG_PASSWORD>@127.0.0.1:5432/madar_food" -c '\dt'
```

لازم تشوف ١٦ جدول، منهم `schema_migrations`, `restaurants`, `dishes`, `orders`, `uploads`.

---

## ٤) شغّل الـAPI

Ubuntu بترجّع Node قديم مع `apt`، فنزّله من NodeSource عشان يبقى 20 أو أحدث (الكود بيحتاج 20+):

```bash
apt install -y git
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt install -y nodejs
node -v      # لازم 20 أو أحدث
```

```bash
mkdir -p /srv && cd /srv
git clone https://github.com/MahmoudAlazazy/Food-Resturant.git
cd Food-Resturant/backend
npm ci --omit=dev
```

متغيرات البيئة: خزّنها في `/etc/madar-api.env` بصلاحية 600، مش في الكود ولا في الريبو.

```bash
cat > /etc/madar-api.env <<'ENV'
PORT=8080
NODE_ENV=production
API_PREFIX=/api
CORS_ORIGIN=*
PUBLIC_BASE_URL=https://api.example.com
DATABASE_URL=postgresql://madar:<STRONG_PASSWORD>@127.0.0.1:5432/madar_food
JWT_SECRET=<LONG_RANDOM_STRING>
JWT_EXPIRES_IN=7d
ENV
chmod 600 /etc/madar-api.env
```

| المتغير | لزمته |
| --- | --- |
| `PORT` | البورت اللي الـAPI بيسمع عليه (nginx بيوصّل عليه) |
| `NODE_ENV` | `production` |
| `API_PREFIX` | `/api` |
| `CORS_ORIGIN` | `*` أو دومين الموقع والتطبيق |
| `PUBLIC_BASE_URL` | الدومين العام للـAPI، الـseed بيبني بيه روابط الصور |
| `DATABASE_URL` | رابط Postgres، وده المتغير الوحيد اللي بيفرق بين سيرفر وسيرفر |
| `JWT_SECRET` | مفتاح توقيع الجلسات؛ لو غيّرته كل المستخدمين هيخرجوا ويعملوا دخول تاني |
| `JWT_EXPIRES_IN` | مدة الجلسة، الافتراضي `7d` |
| `PGSSL` | اختياري: `disable` لو الداتابيز محلية، ومش محتاجه هنا |
| `PG_POOL_SIZE` | اختياري، الافتراضي 5 |
| `DEMO_PASSWORD` | اختياري: باسورد الحساب المزروع لو حبيت تغيّره |

شغّل الـAPI كخدمة بتقوم لوحدها بعد أي restart:

```bash
cat > /etc/systemd/system/madar-api.service <<'UNIT'
[Unit]
Description=Madar Food API
After=network.target postgresql.service

[Service]
Type=simple
User=www-data
WorkingDirectory=/srv/Food-Resturant/backend
EnvironmentFile=/etc/madar-api.env
ExecStart=/usr/bin/node src/server.js
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

chown -R www-data:www-data /srv/Food-Resturant
systemctl daemon-reload
systemctl enable --now madar-api
systemctl status madar-api --no-pager
```

اتأكد إنه شغال محليًا:

```bash
curl -s localhost:8080/health
```

---

## ٥) nginx + شهادة SSL

```bash
apt install -y nginx certbot python3-certbot-nginx

cat > /etc/nginx/sites-available/madar-api <<'CONF'
server {
  listen 80;
  server_name api.example.com;

  client_max_body_size 6M;   # صور المنتجات حدها 5MB

  location / {
    proxy_pass http://127.0.0.1:8080;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }
}
CONF

ln -sf /etc/nginx/sites-available/madar-api /etc/nginx/sites-enabled/madar-api
nginx -t && systemctl reload nginx
certbot --nginx -d api.example.com --redirect -m <YOUR_EMAIL> --agree-tos -n
```

`client_max_body_size 6M` مهم: من غيره رفع صورة منتج أكبر من 1MB هيرجع 413 من nginx قبل ما يوصل للـAPI.

---

## ٦) بعد ما الـAPI يقوم

- أول ما الـAPI بيقوم بيعمل حاجتين لوحده: بيطبّق أي migration جديدة، ولو الداتابيز فاضية بيكتب الـseed فيها. النسخة المسترجعة مش فاضية، فمش هيكتب حاجة.
- لو الـAPI مش بيقوم، شوف اللوج: `journalctl -u madar-api -n 100 --no-pager`. أشهر سبب هو `DATABASE_URL` غلط.

---

## ٧) حدّث التطبيق والـPOS

الاتنين بياخدوا عنوان الـAPI وقت البناء، مش من إعدادات:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://api.example.com/api
```

- التطبيق (customer app) في `app/`.
- الـPOS في `pos/`.
- نفس القيمة بتروح في `render.yaml` لو لسه بتنشر الـstatic sites على Render، أو في أي مكان تاني بتنشر منه.

---

## ٨) التحقق إن البيانات وصلت (متعملهاش من غير الخطوة دي)

الريبو فيه سكريبت بيعمل الفحص كله لوحده. خد "لقطة" من الـAPI القديم قبل النقل، وقارن بعد النقل:

```bash
cd backend
node scripts/verify-durability.js snapshot https://madar-food-api.onrender.com /tmp/before.json
# بعد ما الـAPI الجديد يقوم:
node scripts/verify-durability.js compare https://api.example.com /tmp/before.json
```

لازم تشوف `11/11 checks passed`. السكريبت بيعمل حساب، ويحفظ رقم فون، وعنوان، وكارت، وبيحط أوردر، وبيرفع صورة، وبعدين بيتأكد إنهم كلهم موجودين، وإن الـ12 مطعم بصورهم ومنيوهم رجعوا زي ما كانوا.

ولو عايز تتأكد من الداتابيز نفسها:

```bash
cd /srv/Food-Resturant/backend
DATABASE_URL="postgresql://madar:<STRONG_PASSWORD>@127.0.0.1:5432/madar_food" node scripts/db-report.js
```

المفروض تشوف: `users`, `restaurant_accounts` = 4, `restaurants` = 12, `categories` = 20, `dishes` = 79, `orders` = 16 أو أكتر, `uploads` = عدد الصور اللي اترفعت, `governorates` = 27, `centers` = 382, و`migrations` = 1.

---

## ٩) بعد ما تتأكد

1. غيّر `PUBLIC_BASE_URL` لو الدومين اتغيّر (روابط الصور المزروعة مبنية عليه).
2. سيب Render شغال يوم كامل كاحتياطي، وبعدين امسح السيرفس أو خليه على الخطة المجانية لحد ما يتمسح لوحده.
3. امسح ملف النسخة من السيرفر لو مش محتاجه: `rm /root/madar_food.dump` (فيه بيانات المستخدمين).
4. خد نسخة احتياطية أسبوعية من السيرفر الجديد:

```bash
mkdir -p /var/backups/madar
pg_dump "postgresql://madar:<STRONG_PASSWORD>@127.0.0.1:5432/madar_food" -Fc \
  -f /var/backups/madar/madar_food-$(date +%F).dump
```

وحطها في cron:

```bash
echo '0 3 * * * pg_dump "postgresql://madar:<STRONG_PASSWORD>@127.0.0.1:5432/madar_food" -Fc -f /var/backups/madar/madar_food-$(date +\%F).dump' | crontab -
```
