# HurdanVet — Хурдан морь, таван хошуу малын эмнэлгийн нэгдсэн апп

**ШУТИС – Мэдээлэл холбооны технологийн сургууль**
**Хичээл:** Мобайл программчлал (F.CSM317), 2026–2027 оны хичээлийн жил

Уяач, малчдад зориулсан мобайл апп: хурдан морины эмчилгээ арчилгааны гарын авлага, таван хошуу малын вакцинжуулалт ба хугацаат эмчилгээний сарын хуваарь, малын эмчийн дуудлага (өгөх, хүлээн авах, төлөв хянах).

> Эмийн нэр, тун, давтамжийг зөвхөн малын эмч тогтооно. Апп дахь мэдээлэл нь ерөнхий чиглүүлэг бөгөөд эмчийн үзлэгийг орлохгүй. Вакцины хуваарь нь жишиг бөгөөд бүс нутгаар өөрчлөгдөнө.

## Боломжууд

| Таб | Агуулга |
|---|---|
| Хуваарь | Сараар шүүсэн вакцинжуулалт, хугацаат эмчилгээний сануулга |
| Хурдан морь | 6 чиглэлийн гарын авлага (бэлтгэл, сэргээлт, хөл/үе мөч, амьсгал, тэжээл, өвчин) |
| Миний мал | Мал, хурдан морины бүртгэл (төрөл, нас, жин) |
| Дуудлага | Дуудлага өгөх (байршил, шинж тэмдэг, зураг, яаралтай байдал); эмч хүлээн авч төлөв өөрчилнө |
| Профайл | Хэрэглэгчийн мэдээлэл, гарах; эмчид жишиг өгөгдөл оруулах товч |

Дуудлагын төлөв: `Хүлээгдэж буй → Эмч хүлээн авсан → Замдаа яваа → Эмчилгээ хийгдсэн`.

## Дүрүүд

- **herder (Уяач / Малчин):** бүртгүүлэхэд автоматаар олгогдоно.
- **vet (Малын эмч, админ үүрэгтэй):** Security Rules-ээр хэрэглэгч өөрөө авч чадахгүй. Firebase Console → Firestore → `users/{uid}` → `role` талбарыг `vet` болгоно.

## Технологи

Flutter (Dart), Firebase Authentication, Cloud Firestore, Firestore Security Rules. Cloud Functions болон Firebase Storage ашиглахгүй (Spark үнэгүй төлөвлөгөөнд нийцнэ). Зургийг шахаж (700 KB-аас бага) `media` collection-д Blob хэлбэрээр хадгална. Дизайн: Figma.

## Firestore бүтэц

| Collection | Агуулга |
|---|---|
| `users` | name, phone, aimag, role |
| `animals` | ownerId, name, type, ageYears, weightKg, isRacehorse, notes |
| `schedules` | title, kind (vaccine / treatment), animalTypes, months, note |
| `guides` | order, category, title, summary, content |
| `vetCalls` | ownerId, animalType, headCount, aimag, location, symptoms, urgency, status, vetId, mediaId |
| `treatments` | callId, ownerId, vetId, diagnosis, notes |
| `media` | kind, ownerId, parentId, data (Blob) |

## Төслийн бүтэц

```text
lib/
├── main.dart               # Firebase эхлүүлэлт, нэвтрэлт/дүр шалгах
├── firebase_options.dart   # flutterfire configure-аар дарагдана
├── auth/                   # Нэвтрэх, бүртгүүлэх, нууц үг сэргээх
├── core/                   # theme, constants, seed_data
├── models/                 # AppUser, Animal, ScheduleItem, Guide, VetCall, Treatment
├── services/               # auth_service, db_service, media_service
├── shell/                  # Доод навигаци (5 таб)
├── home/                   # Сарын хуваарь
├── racehorse/              # Хурдан морины гарын авлага
├── livestock/              # Мал бүртгэл
├── vet_call/               # Дуудлага өгөх, жагсаалт, дэлгэрэнгүй
└── profile/                # Профайл
firestore.rules             # Security Rules
```

## Суулгах, ажиллуулах

1. Flutter SDK 3.x суулгаж `flutter doctor` ажиллуулна.
2. [Firebase Console](https://console.firebase.google.com)-д төсөл үүсгэж **Authentication → Email/Password**-г идэвхжүүлээд **Cloud Firestore** үүсгэнэ.
3. `firestore.rules` файлын агуулгыг Firestore → Rules хэсэгт буулгаж Publish хийнэ.
4. Төслийн хавтаснаас Firebase-ийг холбоно:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
5. Сангуудыг суулгаж ажиллуулна:
   ```bash
   flutter pub get
   flutter run
   ```
6. Апп-д бүртгүүлээд Firebase Console-оос өөрийн `users/{uid}.role`-ийг `vet` болгож, дахин нэвтэрч Профайл хэсгээс **Жишиг өгөгдөл оруулах** товчийг дарна (хуваарь, гарын авлага орно).
7. APK: `flutter build apk --release`

Эхний ачаалалд `pubspec.yaml` дахь сангийн хувилбар таны Flutter-т таарахгүй бол `flutter pub upgrade --major-versions` ажиллуулна.

## Хязгаарлалт ба цаашдын хөгжүүлэлт

- Бизнес логик клиент талд ажиллана; найдвартай болгохын тулд цаашид сервер талын логик хэрэгтэй.
- Хэрэгжээгүй: GPS маршрут, push мэдэгдэл (FCM), шинж тэмдгийн автомат зөвлөгөө, офлайн кэшийн тусгай тохиргоо.
- Хуваарь, гарын авлагын агуулга нь жишиг. Албан ёсны зааврын дагуу малын эмч шинэчилнэ.

## Холбоосууд

- Figma: _[холбоос оруулах]_
- GitHub: _[холбоос оруулах]_
