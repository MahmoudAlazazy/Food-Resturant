# خطة الباك إند (مؤجلة لحد موافقة المستخدم)

المرحلة دي مش هتتنفذ غير لما المستخدم يقول. الهدف: داتا مولّدة (seed) تغذّي تطبيق اليوزر بدل الريبوزيتوري المحلي، من غير أي تغيير في الشاشات.

## قاعدة الاستعداد الحالية
كل `feature` فيها `domain/repositories/<x>_repository.dart` كواجهة محايدة (مفيش Flutter ولا packages خارجية)، والـ`Local<X>Repository` في `data/repositories/` بيحققها. عشان كده إضافة `Api<X>Repository` بعدين = ملف جديد + تغيير مزوّد Riverpod واحد، والشاشات متتلمسش.

## الجداول
| الجدول | أهم الأعمدة |
| --- | --- |
| `categories` | id, name, image, sort |
| `restaurants` | id, name, address, image, rating, rating_count, delivery_fee, delivery_time, is_open |
| `dishes` | id, restaurant_id, name, description, image, price, old_price, rating, rating_count, category_id |
| `offers` | id, title, subtitle, image, discount_percent, dish_id, expires_at |
| `users` | id, name, email, phone, avatar, created_at |
| `addresses` | id, user_id, label, line, city, is_default |
| `payment_methods` | id, user_id, brand, last4, is_default |
| `orders` | id, user_id, restaurant_id, status, subtotal, delivery_fee, discount, total, placed_at |
| `order_items` | id, order_id, dish_id, name_snapshot, unit_price, qty, variant |
| `favorites` | user_id, target_type (dish/restaurant), target_id |
| `cart_items` | user_id, dish_id, qty, variant |

الأسعار كلها `int` بالدينار الجزائري (DZD) زي الواجهة، مفيش floats.

## الـendpoints
- `GET /categories`, `GET /restaurants?category=&q=`, `GET /restaurants/{id}`
- `GET /dishes?restaurant_id=&category=&q=`, `GET /dishes/{id}`
- `GET /offers`
- `GET /me`, `PATCH /me`
- `GET/POST/DELETE /me/addresses`, `GET/POST/DELETE /me/payment-methods`
- `GET /me/favorites`, `POST /me/favorites`, `DELETE /me/favorites/{type}/{id}`
- `GET/PUT /me/cart`, `POST /me/cart/items`, `PATCH /me/cart/items/{id}`, `DELETE /me/cart/items/{id}`
- `GET /me/orders?status=active|past`, `GET /orders/{id}`, `POST /orders` (checkout), `POST /orders/{id}/rate`
- `POST /auth/login`, `POST /auth/register`, `POST /auth/forgot-password`, `POST /auth/verify-code`, `POST /auth/reset-password`
- `GET /notifications`

كل الردود بنفس شكل الـentities الحالية (`FavoriteItem`, `CartState`, `OrderSummary` …) عشان الـmodel في `data/models/` يعمل `fromJson` مباشرة.

## شكل الـseed
سكربت واحد يولّد JSON ثابت (نفس البذرة كل مرة): 4 تصنيفات، 8 مطاعم، ~40 طبق موزّعين، 5 عروض، 3 أوردرات (واحد delivered وواحد active)، بروفايل واحد + عنوانين + كارت واحد. الصور تفضل من `assets/images` أو روابط ثابتة.

## قواعد الكود النضيف للباك إند (شرط المستخدم)
- **طبقات واضحة**: `routes` ← `controllers` (استقبال الطلب وتحويله للـservice وبس) ← `services` (كل المنطق) ← `repositories` (كل الوصول للداتا). ممنوع SQL أو استعلام جوه controller، وممنوع منطق أعمال جوه route.
- **DTO + validation** على كل input (body / params / query)، ورد خطأ موحّد الشكل: `{ "error": { "code": "...", "message": "...", "details": [] } }` بنفس الشكل في كل الحالات.
- **config وsecrets من الـenv** بس: `config/` بيقرأ المتغيرات ويتحقق منها عند الإقلاع، ومفيش أي قيمة أو سر مكتوب في الكود.
- **migration و seed script منفصلين**، والـseed idempotent (يتشغل أكتر من مرة من غير تكرار: upsert بمفتاح ثابت).
- **نفس الـconventions** في كل الملفات (تسمية، ترتيب، شكل الرد)، ومفيش ملف ضخم: كل ملف مسؤولية واحدة.
