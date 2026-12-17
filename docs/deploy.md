# النشر على Render

الريبو فيه خدمتين: static site للتطبيق (Flutter web) وweb service للـAPI (Node/Express).
الملف `render.yaml` في جذر الريبو بيوصف الاتنين.

## ١) الـAPI (Web Service)
| البند | القيمة |
| --- | --- |
| Root Directory | `backend` |
| Environment | Node |
| Build Command | `npm ci --omit=dev || npm install --omit=dev` |
| Start Command | `node src/server.js` |
| Health Check Path | `/health` |
| Instance | Free |

Environment variables:
| المتغير | القيمة |
| --- | --- |
| `PORT` | Render بيحدده تلقائيًا (الكود بيقراه) |
| `NODE_ENV` | `production` |
| `CORS_ORIGIN` | `*` في المرحلة دي، أو دومين الـstatic site |
| `API_PREFIX` | `/api` |
| `DATABASE_URL` | رابط Postgres اللي الـAPI بيقرا ويكتب منه (من غير كده بيرجع للمخزن في الذاكرة) |
| `JWT_SECRET` | مفتاح توقيع جلسة المستخدم، لازم قيمة عشوائية طويلة في production |
| `JWT_EXPIRES_IN` | مدة الجلسة، الافتراضي `7d` |
| `DEMO_PASSWORD` | باسورد الحساب المزروع (`amine@madar.food`)، الافتراضي `MadarFood2026!` |

ملاحظات:
- الخطة المجانية بتنام بعد فترة سكون وتاخد حوالي ٥٠ ثانية تصحى. التطبيق لازم يستحمل ده: timeout أطول (٣٠ ثانية) وحالة تحميل واضحة بدل شاشة فاضية.
- الداتا في Postgres: الـAPI بيعمل migrate ويكمّل الـseed عند الإقلاع لو الداتابيز فاضية، والـseed idempotent، فإعادة التشغيل مش بتضيّع حاجة.
- Dockerfile موجود لو احتجت Docker environment: `docker build -t madar-api ./backend && docker run -p 8080:8080 madar-api`.

## ٢) التطبيق (Static Site)
| البند | القيمة |
| --- | --- |
| Root Directory | `.` (جذر الريبو) |
| Environment | Static Site |
| Build Command | `git clone https://github.com/flutter/flutter.git -b stable --depth 1 /opt/flutter && export PATH="$PATH:/opt/flutter/bin" && flutter config --enable-web && flutter pub get && flutter build web --release --dart-define=API_BASE_URL=https://madar-food-api.onrender.com/api` |
| Publish Directory | `build/web` |

Environment variables:
| المتغير | القيمة |
| --- | --- |
| `API_BASE_URL` | `https://madar-food-api.onrender.com/api` (العنوان النهائي الشغال) |

عنوان الـAPI بيتقرأ في التطبيق من `--dart-define=API_BASE_URL`، والقيمة الافتراضية `http://localhost:8080/api` للتطوير المحلي فقط — مفيش عنوان مكتوب جوه الكود.

## ٣) بعد أول نشر
1. افتح `https://madar-food-api.onrender.com/health` للتأكد إنه شغال.
2. افتح `https://madar-food-api.onrender.com/docs` لمراجعة الـendpoints.

> ملاحظة: الـAPI مستضاف على `https://madar-food-api.onrender.com`، فالعنوان اللي بيتحط في `API_BASE_URL` هو `https://madar-food-api.onrender.com/api` (بإضافة `/api` لأن كل الـendpoints تحت البادئة دي).
3. حدّث `API_BASE_URL` في الـstatic site لو الدومين اتغير وأعد النشر.
4. لو CORS اتقفل على دومين الـstatic site، أضفه في `CORS_ORIGIN` (مفصول بفاصلة لو أكتر من واحد).

## اللي محتاجينه من المستخدم
- اسم الـservice للـAPI والـstatic site (أو الموافقة على الأسماء الافتراضية في `render.yaml`).
- تأكيد إن المنفذ الافتراضي `8080` مناسب (Render بيحدد `PORT` تلقائيًا والكود بيقراه).
- الدومين النهائي للـstatic site لو عايز CORS مقفول عليه بدل `*`.
