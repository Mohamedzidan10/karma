# Karam ERP System

نظام إدارة الموارد المؤسسية (ERP) مبني على .NET Core و Next.js

## 🚀 الميزات

### 📊 لوحة التحكم (Dashboard)
- نظرة عامة على النظام
- إحصائيات المستخدمين والشركات
- النشاط الحديث
- إجراءات سريعة

### 👥 إدارة المستخدمين (Users Management)
- إنشاء وتعديل وحذف المستخدمين
- تعيين الأدوار والصلاحيات
- إدارة الحسابات والتفعيل
- البحث والتصفية

### 🏢 إدارة الشركات (Companies Management)
- إدارة الشركات المسجلة
- تفاصيل الشركات والاتصال
- البحث والتصفية

### 🛡️ إدارة الأدوار (Roles Management)
- إنشاء وتعديل الأدوار
- تعيين الصلاحيات للأدوار
- إدارة المستخدمين في كل دور

### 🔐 إدارة الصلاحيات (Permissions Management)
- **جديد**: إدارة الصلاحيات حسب الفئات
- تفعيل/إلغاء تفعيل الصلاحيات
- البحث والتصفية حسب الفئة
- ملخص الفئات والصلاحيات

### 📢 الإشعارات (Notifications)
- **جديد**: عرض قائمة الإشعارات
- تصفية الإشعارات (الكل/مقروء/غير مقروء)
- تحديد كمقروء/حذف الإشعارات
- مؤشرات بصرية للحالة

### 📊 التقارير (Reports)
- **جديد**: تقارير المستخدمين والشركات
- تقارير النشاط والأداء
- إنشاء وتحميل التقارير
- إحصائيات سريعة للنظام

### ⚡ مراقبة الأداء (Performance Monitoring)
- **جديد**: مراقبة أداء النظام
- مؤشرات CPU والذاكرة والقرص
- مراقبة حركة الشبكة
- تنبيهات الأداء

### 📋 سجل المراجعة (Audit Log)
- تتبع جميع العمليات
- سجل التغييرات
- البحث والتصفية

## 🎨 التصميم

### نظام الألوان الجديد
- **الألوان الأساسية**: أزرق بترولي (#2563EB)
- **الخلفيات**: رمادي فاتح (#F8FAFC) وأبيض (#FFFFFF)
- **النصوص**: أسود داكن (#0F172A) ورمادي متوسط (#94A3B8)
- **الحالات**: أخضر نجاح، أحمر خطأ، أصفر تحذير، بنفسجي تكميلي

### التصميم المتجاوب
- يعمل على جميع أحجام الشاشات
- دعم RTL للغة العربية
- مكونات قابلة لإعادة الاستخدام

## 🌐 اللغات المدعومة

- **العربية** (الافتراضية)
- **الإنجليزية**

## 🛠️ التقنيات المستخدمة

### Backend (.NET Core)
- ASP.NET Core Web API
- Entity Framework Core
- SQL Server / SQLite
- JWT Authentication
- Swagger Documentation

### Frontend (Next.js)
- Next.js 15.4.5
- React 18
- TypeScript
- Tailwind CSS
- i18next للترجمة
- Zustand لإدارة الحالة
- React Hook Form
- Zod للتحقق من البيانات

## 🚀 التثبيت والتشغيل

### المتطلبات
- .NET 8.0 SDK
- Node.js 18+
- SQL Server أو SQLite

### تشغيل النظام

1. **تشغيل الباك إند**:
   ```bash
   cd Karam.API
   dotnet run
   ```

2. **تشغيل الفرونت إند**:
   ```bash
   cd karam-frontend
   npm install
   npm run dev
   ```

3. **استخدام السكريبت**:
   ```bash
   .\run-system-stable.ps1
   ```

### فحص الحالة
```bash
.\check-status.ps1
```

## 📱 الوصول للنظام

- **التطبيق**: http://localhost:3000 (أو 3001-3004)
- **API Docs**: http://localhost:5000/swagger
- **Health Check**: http://localhost:5000/health

## 🔧 الإعدادات

### متغيرات البيئة
```env
# Database
ConnectionStrings__DefaultConnection=Server=localhost;Database=KaramDB;Trusted_Connection=true;

# JWT
Jwt__Key=your-secret-key-here
Jwt__Issuer=KaramERP
Jwt__Audience=KaramERPUsers

# CORS
AllowedOrigins=http://localhost:3000,http://localhost:3001
```

## 📁 بنية المشروع

```
karmaAPI/
├── Karam.API/                 # Backend API
│   ├── Controllers/           # API Controllers
│   ├── Services/             # Business Logic
│   ├── Data/                 # Data Access
│   └── Models/               # Data Models
├── Karam.Domain/             # Domain Entities
├── karam-frontend/           # Frontend Application
│   ├── src/
│   │   ├── app/              # Next.js App Router
│   │   ├── components/       # React Components
│   │   ├── pages/            # Page Components
│   │   ├── contexts/         # React Contexts
│   │   ├── stores/           # Zustand Stores
│   │   ├── locales/          # Translation Files
│   │   └── i18n/             # i18n Configuration
│   └── public/               # Static Assets
└── scripts/                  # PowerShell Scripts
```

## 🔐 الأمان

- JWT Authentication
- Role-based Authorization
- Permission-based Access Control
- Audit Logging
- Input Validation
- CORS Configuration

## 📈 الأداء

- مراقبة أداء النظام في الوقت الفعلي
- مؤشرات الأداء الرئيسية
- تنبيهات الأداء
- تحسين الاستعلامات

## 🤝 المساهمة

1. Fork المشروع
2. إنشاء فرع للميزة الجديدة
3. Commit التغييرات
4. Push للفرع
5. إنشاء Pull Request

## 📄 الترخيص

هذا المشروع مرخص تحت رخصة MIT.

## 📞 الدعم

للدعم الفني أو الاستفسارات، يرجى التواصل عبر:
- البريد الإلكتروني: support@karam-erp.com
- GitHub Issues: [رابط المشروع]

---

**تم تطوير هذا النظام بواسطة فريق Karam ERP** 🚀 