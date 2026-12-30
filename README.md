# Violet Spend Tracker

[English](#english) | [中文](#中文) | [हिन्दी](#हिन्दी) | [Español](#español) | [Français](#français) | [العربية](#العربية) | [বাংলা](#বাংলা) | [Português](#português) | [Русский](#русский) | [日本語](#日本語)

---

<a id="english"></a>
## English

Offline personal finance app built with Flutter. It stores all records in one portable SQLite `.db` file and uses integer cents for every monetary column.

### Stack

- Flutter and Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3`, and `sqlite3_flutter_libs`
- Riverpod `^3.5.0` with `riverpod_annotation` and `riverpod_generator`
- `fl_chart ^0.70.2` for charts
- `intl ^0.20.2` for `BRL` currency and `pt_BR` date formatting
- `google_fonts ^6.3.3` with bundled `Plus Jakarta Sans` font files
- `lucide_icons_flutter` for icons
- `flutter_local_notifications ^19.1.0` and `timezone ^0.10.0` for local alerts
- `path_provider`, `file_picker`, and `share_plus` for `.db` export and restore
- `crypto ^3.0.6` for optional SHA-256 local lock

### Features

- Stores every monetary value as `INTEGER` cents in SQLite and formats values to `BRL` only in the UI.
- Runs an onboarding flow where a new user enters a display name and picks Brazilian financial institutions, with an option to add custom ones at any time.
- Records, edits, and deletes incomes, expenses, and investments linked to financial institutions. Each institution has a unique color that does not repeat across categories.
- Shows a slider on the home balance card to switch between overall balance and per-institution balance.
- Organizes expenses into up to 15 categories with subcategories and unique colors. Incomes and investment categories also use non-overlapping colors. When registering an investment, the color picker appears only when creating a new category.
- Tracks credit cards with closing day, due day, and total limit. Purchases on `credit_card` go to the current month invoice before the closing day, or to the next month invoice on or after the closing day.
- Requires both the funding source institution and destination institution when recording an investment.
- Groups all investments together to compose consolidated statistics and the allocation chart, and adds investment goals with custom flat vector icons.
- Enforces one invoice per card per month with `UNIQUE(credit_card_code, reference_month, reference_year)`. Paying an invoice sets `paidAt` and frees the committed limit immediately.
- Computes invoice totals, committed limit, and available balance through reactive Drift SQL queries.
- Supports recurring incomes and expenses that change the balance only after explicit user confirmation, with in-app and Android local notifications.
- Shows three charts on the home screen for monthly income versus expenses, categories (with a slider between expenses and incomes), and credit card limits.
- Displays recent activity globally both on the home screen and on a separate screen that keeps the balance card and adds live search plus filters for type, period, institution, category, subcategory, and payment method.
- Navigates between Início, Crédito, and Investimentos with a floating bottom bar or horizontal swipe gestures.
- Exports a standalone `.db` snapshot with SQLite `VACUUM INTO` and restores backups by closing Drift, replacing the database file, and resetting `appDatabaseProvider`. The UI never displays the active database path.
- Supports an optional local lock using a SHA-256 hash.

### How to run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

To build a release APK for Android `arm64`:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="中文"></a>
## 中文

使用 Flutter 构建的离线个人理财应用。应用将所有数据保存在单个可移植的 SQLite `.db` 文件中，并用整数分存储所有金额。

### 技术栈

- Flutter 和 Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`、`sqlite3` 和 `sqlite3_flutter_libs`
- Riverpod `^3.5.0`、`riverpod_annotation` 和 `riverpod_generator`
- `fl_chart ^0.70.2` 图表库
- `intl ^0.20.2` 用于 `BRL` 货币和 `pt_BR` 日期格式化
- `google_fonts ^6.3.3` 并内置 `Plus Jakarta Sans` 字体文件
- `lucide_icons_flutter` 图标库
- `flutter_local_notifications ^19.1.0` 和 `timezone ^0.10.0` 用于本地通知
- `path_provider`、`file_picker` 和 `share_plus` 用于导出和恢复 `.db` 文件
- `crypto ^3.0.6` 用于可选的 SHA-256 本地锁

### 功能

- 所有金额在 SQLite 中存为 `INTEGER` 分，仅在界面层格式化为 `BRL`。
- 首次使用时引导用户输入昵称并选择常用巴西金融机构，也可以随时新增自定义机构。
- 支持添加、编辑和删除收入、支出与投资记录。
- 支持最多 15 个支出分类及子分类，且颜色互不重复。收入和投资同样使用独立颜色。
- 支持信用卡管理，记录账单日、还款日和总额度。信用卡消费在账单日前记入当月账单，在账单日及之后记入下月账单。
- 通过 `UNIQUE(credit_card_code, reference_month, reference_year)` 保证每张卡每月只有一张账单。标记已还后立即记录 `paidAt` 并释放已用额度。
- 通过 Drift 的响应式 SQL 查询计算账单总额、已用额度和可用余额。
- 支持周期性收入和支出，只有用户明确确认后才会影响余额，并提供应用内和 Android 本地提醒。
- 首页提供三类图表，分别为月度收支对比、支出分类占比和信用卡额度。
- 首页展示最近活动，同时提供独立活动页面，保留余额卡片并支持关键词搜索，以及按类型、时间段、分类、子分类和支付方式筛选。
- 可通过底部悬浮导航栏或左右滑动在 Início、Crédito 和 Investimentos 之间切换。
- 使用 SQLite `VACUUM INTO` 导出独立的 `.db` 快照。恢复备份时会关闭 Drift 连接、替换数据库文件并重置 `appDatabaseProvider`。界面不会显示当前数据库文件路径。
- 支持基于 SHA-256 哈希的可选本地锁。

### 运行方式

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

构建 Android `arm64` 发布版 APK：

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="हिन्दी"></a>
## हिन्दी

Flutter से बना ऑफलाइन पर्सनल फाइनेंस ऐप। यह सारा डेटा एक ही पोर्टेबल SQLite `.db` फाइल में सेव करता है और सभी रकम को पूर्णांक सेंट में रखता है।

### स्टैक

- Flutter और Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3` और `sqlite3_flutter_libs`
- Riverpod `^3.5.0`, `riverpod_annotation` और `riverpod_generator`
- चार्ट के लिए `fl_chart ^0.70.2`
- `BRL` मुद्रा और `pt_BR` तारीख के लिए `intl ^0.20.2`
- बंडल किए गए `Plus Jakarta Sans` फॉन्ट के साथ `google_fonts ^6.3.3`
- आइकन के लिए `lucide_icons_flutter`
- लोकल नोटिफिकेशन के लिए `flutter_local_notifications ^19.1.0` और `timezone ^0.10.0`
- `.db` एक्सपोर्ट और रीस्टोर के लिए `path_provider`, `file_picker` और `share_plus`
- वैकल्पिक SHA-256 लोकल लॉक के लिए `crypto ^3.0.6`

### फीचर्स

- SQLite में हर रकम `INTEGER` सेंट के रूप में सेव होती है और केवल UI में `BRL` में दिखती है।
- पहली बार खोलने पर उपयोगकर्ता अपना नाम डालता है और ब्राज़ील के वित्तीय संस्थान चुनता है। नए संस्थान कभी भी जोड़े जा सकते हैं।
- आय, खर्च और निवेश जोड़ने, संपादित करने और हटाने की सुविधा।
- खर्च के लिए सबकैटेगरी और अलग रंगों के साथ अधिकतम 15 कैटेगरी। आय और निवेश के भी अलग रंग होते हैं।
- क्लोजिंग डे, ड्यू डे और कुल लिमिट के साथ क्रेडिट कार्ड प्रबंधन। क्लोजिंग डे से पहले की खरीद चालू महीने के बिल में और क्लोजिंग डे या उसके बाद की खरीद अगले महीने के बिल में जाती है।
- `UNIQUE(credit_card_code, reference_month, reference_year)` हर कार्ड के लिए हर महीने एक ही बिल सुनिश्चित करता है। बिल भरने पर `paidAt` सेट होता है और लिमिट तुरंत खाली हो जाती है।
- बिल टोटल, कमिटेड लिमिट और उपलब्ध बैलेंस Drift के रिएक्टिव SQL क्वेरी से निकलते हैं।
- आवर्ती आय और खर्च केवल उपयोगकर्ता की पुष्टि के बाद बैलेंस बदलते हैं, साथ में ऐप के अंदर और Android नोटिफिकेशन मिलते हैं।
- होम स्क्रीन पर तीन चार्ट हैं। ये मासिक आय बनाम खर्च, खर्च कैटेगरी और क्रेडिट कार्ड लिमिट दिखाते हैं।
- हाल की गतिविधि होम स्क्रीन और एक अलग स्क्रीन दोनों पर दिखती है। अलग स्क्रीन पर बैलेंस कार्ड रहता है और सर्च के साथ प्रकार, अवधि, कैटेगरी, सबकैटेगरी और भुगतान विधि के फिल्टर मिलते हैं।
- Início, Crédito और Investimentos के बीच नीचे के फ्लोटिंग बार या स्वाइप से बदला जा सकता है।
- ऐप SQLite `VACUUM INTO` से एक स्वतंत्र `.db` स्नैपशॉट एक्सपोर्ट करता है। रीस्टोर करते समय Drift बंद होता है, फाइल बदलती है और `appDatabaseProvider` रीसेट होता है। UI कभी सक्रिय डेटाबेस पथ नहीं दिखाता।
- SHA-256 हैश के साथ वैकल्पिक लोकल लॉक उपलब्ध है।

### चलाने के निर्देश

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Android `arm64` रिलीज़ APK बनाने के लिए:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="español"></a>
## Español

Aplicación de finanzas personales sin conexión creada con Flutter. Guarda todos los datos en un solo archivo SQLite `.db` portátil y almacena cada monto como entero en centavos.

### Stack

- Flutter y Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3` y `sqlite3_flutter_libs`
- Riverpod `^3.5.0` con `riverpod_annotation` y `riverpod_generator`
- `fl_chart ^0.70.2` para gráficos
- `intl ^0.20.2` para formato de moneda `BRL` y fechas en `pt_BR`
- `google_fonts ^6.3.3` con la fuente `Plus Jakarta Sans` incluida en el proyecto
- `lucide_icons_flutter` para íconos
- `flutter_local_notifications ^19.1.0` y `timezone ^0.10.0` para alertas locales
- `path_provider`, `file_picker` y `share_plus` para exportar y restaurar archivos `.db`
- `crypto ^3.0.6` para bloqueo local opcional con SHA-256

### Funcionalidades

- Guarda todos los valores monetarios como `INTEGER` en centavos y convierte a `BRL` solo en la interfaz.
- Incluye una pantalla inicial para definir el nombre y elegir instituciones financieras de Brasil, con opción de agregar nuevas en cualquier momento.
- Permite crear, editar y eliminar ingresos, gastos e inversiones.
- Organiza los gastos en hasta 15 categorías con subcategorías y colores únicos. Los ingresos y las inversiones también tienen colores distintos.
- Gestiona tarjetas de crédito con día de cierre, día de vencimiento y límite total. Las compras con `credit_card` entran en la factura del mes actual antes del día de cierre, y en la del mes siguiente desde ese día.
- Garantiza una sola factura por tarjeta y mes con `UNIQUE(credit_card_code, reference_month, reference_year)`. Al pagar una factura, registra `paidAt` y libera el límite de inmediato.
- Calcula el total de la factura, el límite comprometido y el saldo disponible mediante consultas SQL reactivas en Drift.
- Permite configurar ingresos y gastos recurrentes que solo afectan el saldo tras confirmación del usuario, con notificaciones locales en la app y en Android.
- Muestra tres gráficos en la pantalla inicial para comparar ingresos y gastos por mes, categorías de gasto y límite de tarjetas.
- Presenta la actividad reciente en la pantalla inicial y en una vista separada que mantiene la tarjeta de saldo y agrega búsqueda y filtros por tipo, período, categoría, subcategoría y método de pago.
- Permite cambiar entre Início, Crédito e Investimentos usando la barra flotante inferior o deslizando el dedo en horizontal.
- Exporta una copia `.db` independiente con `VACUUM INTO` de SQLite y restaura respaldos cerrando Drift, reemplazando el archivo y reiniciando `appDatabaseProvider`. La ruta activa del archivo `.db` nunca aparece en la interfaz.
- Ofrece bloqueo local opcional con hash SHA-256.

### Cómo ejecutar

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Para generar el APK de lanzamiento para Android `arm64`:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="français"></a>
## Français

Application de finances personnelles hors ligne développée avec Flutter. Elle enregistre toutes les données dans un seul fichier SQLite `.db` portable et stocke chaque montant en centimes entiers.

### Stack

- Flutter et Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3` et `sqlite3_flutter_libs`
- Riverpod `^3.5.0` avec `riverpod_annotation` et `riverpod_generator`
- `fl_chart ^0.70.2` pour les graphiques
- `intl ^0.20.2` pour la devise `BRL` et les dates `pt_BR`
- `google_fonts ^6.3.3` avec la police `Plus Jakarta Sans` intégrée localement
- `lucide_icons_flutter` pour les icônes
- `flutter_local_notifications ^19.1.0` et `timezone ^0.10.0` pour les alertes locales
- `path_provider`, `file_picker` et `share_plus` pour l'export et la restauration `.db`
- `crypto ^3.0.6` pour le verrouillage local optionnel en SHA-256

### Fonctionnalités

- Stocke chaque montant en `INTEGER` dans SQLite et formate en `BRL` uniquement dans l'interface.
- Propose un premier écran pour saisir son nom et choisir des institutions financières brésiliennes, avec ajout libre à tout moment.
- Permet d'ajouter, modifier et supprimer les revenus, dépenses et investissements.
- Classe les dépenses dans 15 catégories au maximum avec sous-catégories et couleurs uniques. Les revenus et investissements utilisent aussi des couleurs distinctes.
- Gère les cartes de crédit avec jour de clôture, jour d'échéance et plafond total. Un achat par `credit_card` va sur la facture du mois en cours avant le jour de clôture, et sur celle du mois suivant à partir de ce jour.
- Impose une seule facture par carte et par mois avec `UNIQUE(credit_card_code, reference_month, reference_year)`. Le paiement enregistre `paidAt` et libère le plafond aussitôt.
- Calcule le total des factures, le plafond engagé et le solde disponible par requêtes SQL réactives Drift.
- Gère les revenus et dépenses récurrents qui ne modifient le solde qu'après confirmation explicite, avec notifications internes et Android.
- Affiche trois graphiques sur l'écran d'accueil pour les revenus et dépenses mensuels, les catégories de dépenses et les plafonds de cartes.
- Montre l'activité récente sur l'accueil et dans un écran dédié qui conserve la carte de solde avec recherche en direct et filtres par type, période, catégorie, sous-catégorie et moyen de paiement.
- Permet de naviguer entre Início, Crédito et Investimentos via la barre flottante ou par glissement horizontal.
- Exporte un fichier `.db` autonome via `VACUUM INTO` et restaure une sauvegarde en fermant Drift, en remplaçant le fichier et en réinitialisant `appDatabaseProvider`. L'interface n'affiche jamais le chemin actif de la base.
- Inclut un verrouillage local optionnel par hachage SHA-256.

### Lancement

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Pour générer l'APK de release Android `arm64`:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="العربية"></a>
## العربية

تطبيق لإدارة المالية الشخصية يعمل دون اتصال بالإنترنت ومبني باستخدام Flutter. يحفظ التطبيق جميع البيانات في ملف SQLite `.db` واحد قابل للنقل، ويخزن كل المبالغ كأعداد صحيحة بالسنت.

### التقنيات المستخدمة

- Flutter و Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0` و `sqlite3` و `sqlite3_flutter_libs`
- Riverpod `^3.5.0` مع `riverpod_annotation` و `riverpod_generator`
- مكتبة `fl_chart ^0.70.2` للرسوم البيانية
- مكتبة `intl ^0.20.2` لتنسيق عملة `BRL` وتواريخ `pt_BR`
- مكتبة `google_fonts ^6.3.3` مع تضمين خط `Plus Jakarta Sans` محليًا
- مكتبة `lucide_icons_flutter` للأيقونات
- مكتبتا `flutter_local_notifications ^19.1.0` و `timezone ^0.10.0` للإشعارات المحلية
- مكتبات `path_provider` و `file_picker` و `share_plus` لتصدير واستعادة ملف `.db`
- مكتبة `crypto ^3.0.6` لقفل محلي اختياري باستخدام SHA-256

### الميزات

- يخزن التطبيق جميع المبالغ كأعداد `INTEGER` بالسنت في SQLite ويعرضها بصيغة `BRL` في الواجهة فقط.
- يقدم شاشة إعداد أولي لإدخال الاسم واختيار المؤسسات المالية البرازيلية مع إمكانية إضافة مؤسسات أخرى في أي وقت.
- يتيح إضافة وتعديل وحذف الدخل والمصروفات والاستثمارات.
- ينظم المصروفات في حتى 15 فئة مع فئات فرعية وألوان فريدة. يستخدم الدخل والاستثمار أيضًا ألوانًا غير مكررة.
- يدير بطاقات الائتمان مع يوم الإغلاق ويوم الاستحقاق والحد الإجمالي. تدخل مشتريات `credit_card` في فاتورة الشهر الحالي قبل يوم الإغلاق، وفي فاتورة الشهر التالي في يوم الإغلاق أو بعده.
- يضمن فاتورة واحدة لكل بطاقة شهريًا عبر `UNIQUE(credit_card_code, reference_month, reference_year)`. عند دفع الفاتورة يكتب `paidAt` ويحرر الحد فورًا.
- يحسب إجمالي الفاتورة والحد المستخدم والرصيد المتاح عبر استعلامات SQL تفاعلية في Drift.
- يدعم الدخل والمصروفات المتكررة التي لا تغير الرصيد إلا بعد تأكيد المستخدم، مع إشعارات داخل التطبيق وعلى Android.
- يعرض ثلاثة رسوم بيانية في الشاشة الرئيسية للدخل مقابل المصروفات شهريًا وفئات المصروفات وحدود البطاقات.
- يعرض النشاط الأخير في الشاشة الرئيسية وفي شاشة منفصلة تحتفظ ببطاقة الرصيد مع البحث المباشر والتصفية حسب النوع والفترة والفئة والفئة الفرعية وطريقة الدفع.
- يسمح بالتنقل بين Início و Crédito و Investimentos عبر الشريط العائم أو السحب الأفقي.
- يصدر نسخة `.db` مستقلة باستخدام `VACUUM INTO` في SQLite، ويستعيد النسخ الاحتياطية بإغلاق Drift واستبدال الملف وإعادة تهيئة `appDatabaseProvider`. لا تعرض الواجهة مسار قاعدة البيانات النشطة أبدًا.
- يوفر قفلًا محليًا اختياريًا عبر تجزئة SHA-256.

### طريقة التشغيل

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

لبناء ملف APK نسخة إصدار لأجهزة Android `arm64`:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="বাংলা"></a>
## বাংলা

Flutter দিয়ে তৈরি অফলাইন ব্যক্তিগত হিসাব রাখার অ্যাপ। এটি সব তথ্য একটি পোর্টেবল SQLite `.db` ফাইলে রাখে এবং প্রতিটি টাকার অঙ্ক পূর্ণসংখ্যা সেন্ট হিসেবে সংরক্ষণ করে।

### স্ট্যাক

- Flutter এবং Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3` এবং `sqlite3_flutter_libs`
- Riverpod `^3.5.0`, `riverpod_annotation` এবং `riverpod_generator`
- চার্টের জন্য `fl_chart ^0.70.2`
- `BRL` মুদ্রা ও `pt_BR` তারিখের জন্য `intl ^0.20.2`
- অ্যাপের ভেতরে রাখা `Plus Jakarta Sans` ফন্টসহ `google_fonts ^6.3.3`
- আইকনের জন্য `lucide_icons_flutter`
- লোকাল নোটিফিকেশনের জন্য `flutter_local_notifications ^19.1.0` এবং `timezone ^0.10.0`
- `.db` এক্সপোর্ট ও রিস্টোরের জন্য `path_provider`, `file_picker` এবং `share_plus`
- ঐচ্ছিক SHA-256 লোকাল লকের জন্য `crypto ^3.0.6`

### বৈশিষ্ট্য

- SQLite-এ প্রতিটি টাকার অঙ্ক `INTEGER` সেন্ট হিসেবে থাকে এবং শুধু UI-তে `BRL` ফরম্যাটে দেখায়।
- প্রথমবার খোলার সময় ব্যবহারকারী নাম দেয় এবং ব্রাজিলের আর্থিক প্রতিষ্ঠান বেছে নেয়। পরে যেকোনো সময় নতুন প্রতিষ্ঠান যোগ করা যায়।
- আয়, ব্যয় এবং বিনিয়োগ যোগ, সম্পাদনা এবং মুছে ফেলা যায়।
- ব্যয় সর্বোচ্চ ১৫টি ক্যাটাগরি ও সাবক্যাটাগরিতে আলাদা রঙে ভাগ করা যায়। আয় এবং বিনিয়োগেরও আলাদা রঙ থাকে।
- ক্লোজিং ডে, ডিউ ডে এবং মোট লিমিটসহ ক্রেডিট কার্ড পরিচালনা করা যায়। ক্লোজিং ডে-এর আগের খরচ চলতি মাসের বিলে এবং ক্লোজিং ডে বা তার পরের খরচ পরের মাসের বিলে যায়।
- `UNIQUE(credit_card_code, reference_month, reference_year)` প্রতি কার্ডে প্রতি মাসে একটি বিল নিশ্চিত করে। বিল পরিশোধ করলে `paidAt` সেট হয় এবং লিমিট সাথে সাথে মুক্ত হয়।
- Drift-এর রিঅ্যাক্টিভ SQL কোয়েরি দিয়ে বিলের মোট, ব্যবহৃত লিমিট এবং উপলব্ধ ব্যালেন্স হিসাব হয়।
- নিয়মিত আয় ও ব্যয় শুধু ব্যবহারকারীর নিশ্চিতকরণের পর ব্যালেন্স বদলায়, সাথে অ্যাপের ভেতরে ও Android নোটিফিকেশন দেয়।
- হোম স্ক্রিনে তিনটি চার্ট আছে। এগুলো মাসিক আয় বনাম ব্যয়, ব্যয়ের ক্যাটাগরি এবং ক্রেডিট কার্ড লিমিট দেখায়।
- সাম্প্রতিক লেনদেন হোম স্ক্রিনে এবং আলাদা স্ক্রিনে দেখা যায়। আলাদা স্ক্রিনে ব্যালেন্স কার্ড থাকে এবং সার্চের সাথে ধরন, সময়সীমা, ক্যাটাগরি, সাবক্যাটাগরি এবং পেমেন্ট পদ্ধতির ফিল্টার পাওয়া যায়।
- নিচের ফ্লোটিং বার বা ডানে-বামে সোয়াইপ করে Início, Crédito ও Investimentos স্ক্রিনে যাওয়া যায়।
- SQLite `VACUUM INTO` ব্যবহার করে আলাদা `.db` স্ন্যাপশট এক্সপোর্ট করে। রিস্টোরের সময় Drift বন্ধ হয়, ফাইল বদলায় এবং `appDatabaseProvider` রিসেট হয়। UI কখনো সক্রিয় ডাটাবেস ফাইলের পাথ দেখায় না।
- SHA-256 হ্যাশ দিয়ে ঐচ্ছিক লোকাল লক চালু করা যায়।

### চালানোর নিয়ম

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Android `arm64` রিলিজ APK তৈরি করতে:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="português"></a>
## Português

Aplicativo de controle financeiro pessoal 100% offline feito com Flutter. Todos os dados ficam em um único arquivo SQLite `.db` portátil, com os valores monetários salvos como inteiros em centavos.

### Stack

- Flutter e Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3` e `sqlite3_flutter_libs`
- Riverpod `^3.5.0` com `riverpod_annotation` e `riverpod_generator`
- `fl_chart ^0.70.2` para gráficos
- `intl ^0.20.2` para moeda `BRL` e datas em `pt_BR`
- `google_fonts ^6.3.3` com a fonte `Plus Jakarta Sans` empacotada no projeto
- `lucide_icons_flutter` para ícones
- `flutter_local_notifications ^19.1.0` e `timezone ^0.10.0` para notificações locais
- `path_provider`, `file_picker` e `share_plus` para exportar e restaurar o arquivo `.db`
- `crypto ^3.0.6` para bloqueio local opcional com SHA-256

### Funcionalidades

- Armazena todo valor monetário como `INTEGER` em centavos no SQLite e formata em `BRL` apenas na interface.
- Exibe um fluxo inicial para informar o nome de exibição e escolher instituições financeiras do Brasil, com opção de cadastrar outras a qualquer momento.
- Permite cadastrar, editar e excluir receitas, despesas e investimentos vinculados a instituições financeiras. Cada instituição recebe uma cor exclusiva que não se repete.
- Exibe um slider no card de saldo disponível da tela inicial para alternar entre o saldo geral e o saldo por instituição.
- Organiza despesas em até 15 categorias com subcategorias e cores exclusivas. Receitas e categorias de investimento também usam cores que não se repetem. Ao registrar um investimento, a escolha de cor aparece apenas ao cadastrar uma nova categoria.
- Exige informar a instituição de onde saiu o dinheiro e a instituição de destino ao registrar um investimento.
- Reúne todos os investimentos juntos para compor as estatísticas e o gráfico por categoria, sem separar aportes individualmente na tela principal de investimentos.
- Adiciona metas de investimento com ícones planos vetoriais personalizados seguindo o design system do aplicativo.
- Gerencia cartões de crédito com dia de fechamento, vencimento e limite total. Compras com `credit_card` entram na fatura do mês atual antes do fechamento, e na fatura do mês seguinte a partir do dia de fechamento.
- Garante uma única fatura por cartão e mês com `UNIQUE(credit_card_code, reference_month, reference_year)`. Ao pagar uma fatura, o app preenche `paidAt` e libera o limite na hora.
- Calcula total da fatura, limite comprometido e saldo disponível por consultas SQL reativas no Drift.
- Permite configurar receitas e despesas recorrentes que alteram o saldo apenas após confirmação explícita do usuário, com alertas dentro do app e notificações locais no Android.
- Mostra três gráficos na tela inicial para receitas e despesas por mês, categorias (com slider entre despesas e receitas) e limites dos cartões.
- Exibe a atividade recente global tanto na tela inicial quanto em uma tela dedicada que mantém o card de saldo e inclui pesquisa e filtros por tipo, período, instituição, categoria, subcategoria e método de pagamento.
- Alterna entre Início, Crédito e Investimentos pela barra inferior flutuante ou deslizando o dedo na horizontal.
- Exporta um snapshot `.db` autônomo com `VACUUM INTO` no SQLite e restaura backups fechando o Drift, substituindo o arquivo e reiniciando o `appDatabaseProvider`. O caminho do banco ativo nunca aparece na interface.
- Oferece bloqueio local opcional por hash SHA-256.

### Como executar

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Para gerar o APK de release para Android `arm64`:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="русский"></a>
## Русский

Офлайн-приложение для учета личных финансов на Flutter. Оно хранит все данные в одном переносимом файле SQLite `.db`, а все денежные суммы записывает как целые числа в центах.

### Стек

- Flutter и Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`, `sqlite3` и `sqlite3_flutter_libs`
- Riverpod `^3.5.0`, `riverpod_annotation` и `riverpod_generator`
- `fl_chart ^0.70.2` для графиков
- `intl ^0.20.2` для валюты `BRL` и дат `pt_BR`
- `google_fonts ^6.3.3` со встроенным шрифтом `Plus Jakarta Sans`
- `lucide_icons_flutter` для иконок
- `flutter_local_notifications ^19.1.0` и `timezone ^0.10.0` для локальных уведомлений
- `path_provider`, `file_picker` и `share_plus` для экспорта и восстановления `.db`
- `crypto ^3.0.6` для необязательной локальной блокировки по SHA-256

### Возможности

- Хранит все денежные значения как `INTEGER` в центах в SQLite и форматирует их в `BRL` только в интерфейсе.
- При первом запуске предлагает ввести имя и выбрать бразильские финансовые учреждения. Свои учреждения можно добавить в любой момент.
- Позволяет создавать, редактировать и удалять доходы, расходы и инвестиции.
- Делит расходы на 15 категорий максимум с подкатегориями и уникальными цветами. Доходы и инвестиции тоже используют неповторяющиеся цвета.
- Управляет кредитными картами с днем закрытия, днем оплаты и общим лимитом. Покупки по `credit_card` попадают в счет текущего месяца до дня закрытия и в счет следующего месяца начиная с этого дня.
- Ограничивает число счетов одним в месяц на карту через `UNIQUE(credit_card_code, reference_month, reference_year)`. После оплаты записывается `paidAt` и лимит сразу освобождается.
- Вычисляет сумму счета, занятый лимит и доступный баланс реактивными SQL-запросами Drift.
- Поддерживает повторяющиеся доходы и расходы, которые меняют баланс только после подтверждения пользователя, с уведомлениями в приложении и на Android.
- Показывает три графика на главном экране для сравнения доходов и расходов по месяцам, категорий расходов и лимитов карт.
- Показывает последние операции на главном экране и на отдельном экране, где сохраняется карточка баланса и добавлены поиск и фильтры по типу, периоду, категории, подкатегории и способу оплаты.
- Переключает разделы Início, Crédito и Investimentos через плавающую нижнюю панель или горизонтальный свайп.
- Экспортирует автономный файл `.db` через SQLite `VACUUM INTO` и восстанавливает копии с закрытием Drift, заменой файла и сбросом `appDatabaseProvider`. Путь к активной базе данных в интерфейсе не показывается.
- Включает необязательную локальную блокировку по хешу SHA-256.

### Запуск

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Сборка release APK для Android `arm64`:

```bash
flutter build apk --release --target-platform android-arm64
```

---

<a id="日本語"></a>
## 日本語

Flutter で作ったオフラインの個人家計管理アプリです。すべてのデータを 1 つの持ち運び可能な SQLite `.db` ファイルに保存し、金額はすべて整数のセント単位で記録します。

### 技術スタック

- Flutter と Dart `>=3.10.0 <4.0.0`
- Drift `^2.36.0`、`sqlite3`、`sqlite3_flutter_libs`
- Riverpod `^3.5.0`、`riverpod_annotation`、`riverpod_generator`
- グラフ用の `fl_chart ^0.70.2`
- `BRL` 通貨と `pt_BR` 日付形式用の `intl ^0.20.2`
- `Plus Jakarta Sans` フォントを同梱した `google_fonts ^6.3.3`
- アイコン用の `lucide_icons_flutter`
- ローカル通知用の `flutter_local_notifications ^19.1.0` と `timezone ^0.10.0`
- `.db` のエクスポートと復元用の `path_provider`、`file_picker`、`share_plus`
- 任意の SHA-256 ローカルロック用の `crypto ^3.0.6`

### 機能

- 金額を SQLite 内で `INTEGER` のセント値として保存し、画面表示時のみ `BRL` に変換します。
- 初回起動時に表示名を入力し、ブラジルの金融機関を選択できます。独自の金融機関もいつでも追加できます。
- 収入、支出、投資の登録、編集、削除ができます。
- 支出を最大 15 カテゴリとサブカテゴリに分け、重複しない色を設定できます。収入と投資にも固有の色を使います。
- 締め日、支払日、利用枠を持つクレジットカードを管理します。`credit_card` の支出は締め日前なら当月請求書、締め日以降なら翌月請求書に入ります。
- `UNIQUE(credit_card_code, reference_month, reference_year)` でカードごとに月 1 枚の請求書を保ちます。支払い済みにすると `paidAt` が記録され、利用枠がすぐ解放されます。
- 請求総額、使用済み枠、利用可能残高を Drift のリアクティブ SQL クエリで計算します。
- 定期的な収入と支出に対応し、ユーザーが明示的に確認したときだけ残高を更新します。アプリ内と Android のローカル通知でお知らせします。
- ホーム画面に 3 つのグラフを表示し、月別の収支比較、支出カテゴリ、カード利用枠を確認できます。
- 最近の取引をホーム画面と専用画面の両方に表示します。専用画面では残高カードを維持し、検索と種類、期間、カテゴリ、サブカテゴリ、支払方法の絞り込みが使えます。
- 下部のフローティングバーまたは横スワイプで Início、Crédito、Investimentos を切り替えられます。
- SQLite の `VACUUM INTO` で単体の `.db` スナップショットを書き出します。復元時は Drift を閉じ、ファイルを置き換え、`appDatabaseProvider` を再初期化します。画面に現在のデータベースパスは表示しません。
- SHA-256 ハッシュによる任意のローカルロックに対応しています。

### 実行方法

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

Android `arm64` 向けリリース APK のビルド方法です。

```bash
flutter build apk --release --target-platform android-arm64
```
