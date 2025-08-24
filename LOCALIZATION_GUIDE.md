# دليل نظام التعدد اللغوي الديناميكي - Karam ERP

## نظرة عامة

تم تنفيذ نظام تعدد لغوي ديناميكي شامل في Karam ERP يدعم اللغتين العربية والإنجليزية، مع تحديث فوري للغة عبر API ومزامنة مع الخادم.

## الميزات الرئيسية

### ✅ تم تنفيذها:

1. **ملفات Resource (.resx)**
   - `SharedResource.en.resx` - الرسائل الإنجليزية
   - `SharedResource.ar.resx` - الرسائل العربية

2. **خدمة الترجمة**
   - `ILocalizationService` - واجهة الخدمة
   - `LocalizationService` - تنفيذ الخدمة

3. **Middleware للتعامل مع اللغة**
   - `LocalizationMiddleware` - يحدد اللغة من:
     - JWT Token (الأولوية الأولى)
     - Accept-Language header
     - Query string (?lang=ar)
     - Cookie
     - Default: الإنجليزية

4. **دعم اللغة في JWT**
   - إضافة `language` claim في JWT Token
   - تحديث `IJwtTokenGenerator` و `JwtTokenGenerator`
   - تحديث `UserService` لاستخدام لغة المستخدم

5. **حقل اللغة للمستخدم**
   - إضافة `Language` property في `User` entity
   - Default: "en" (الإنجليزية)

6. **تحديث Validators**
   - جميع Validators تستخدم `LocalizationService`
   - رسائل الأخطاء مترجمة بالكامل

7. **تحديث Services**
   - `CompanyService` - رسائل الأخطاء مترجمة
   - `UserService` - رسائل الأخطاء مترجمة

8. **Frontend Support - الديناميكي**
   - React i18next integration مع تحديث فوري
   - ملفات الترجمة للواجهة الأمامية
   - مكون تغيير اللغة مع API integration
   - دعم RTL للعربية
   - **useEffect للاستماع لتغييرات localStorage**
   - **Custom Events للتواصل بين المكونات**
   - **Context API لإدارة الحالة العامة**
   - **Loading States و Error Handling**
   - **Cross-tab Synchronization**
   - **Server Synchronization على Login**

9. **API Endpoints**
   - `GET /api/localization/current` - الحصول على اللغة الحالية
   - `POST /api/localization/change` - تغيير اللغة
   - `GET /api/localization/supported` - اللغات المدعومة
   - `GET /api/localization/test/{key}` - اختبار الترجمة

## الميزات الديناميكية الجديدة

### 🔄 التحديث الفوري للغة:

```typescript
// تحديث فوري مع API
const { changeLanguage } = useLanguage();
await changeLanguage('ar', token); // يحدث الخادم أيضاً
```

### 📡 المزامنة مع الخادم:

```typescript
// مزامنة تلقائية مع الخادم
const { syncWithServer } = useLanguage();
await syncWithServer(token);
```

### 🎯 الاستماع للتغييرات:

```typescript
// useEffect للاستماع لتغييرات localStorage
useEffect(() => {
  const handleStorageChange = (event: StorageEvent) => {
    if (event.key === 'language') {
      // تحديث فوري للواجهة
    }
  };
  window.addEventListener('storage', handleStorageChange);
}, []);
```

### 🌐 المزامنة عبر التبويبات:

```typescript
// تغيير اللغة في تبويب واحد يحدث جميع التبويبات
window.dispatchEvent(new CustomEvent('languageChanged', { 
  detail: { language: 'ar' } 
}));
```

## كيفية الاستخدام

### Backend (API)

#### 1. استخدام LocalizationService في Controllers:

```csharp
public class ExampleController : ControllerBase
{
    private readonly ILocalizationService _localizationService;

    public ExampleController(ILocalizationService localizationService)
    {
        _localizationService = localizationService;
    }

    [HttpGet]
    public IActionResult GetMessage()
    {
        var message = _localizationService.GetString("CompanyNameRequired");
        return Ok(new { Message = message });
    }
}
```

#### 2. استخدام LocalizationService في Validators:

```csharp
public class CreateCompanyValidator : AbstractValidator<CreateCompanyCommand>
{
    public CreateCompanyValidator(ILocalizationService localizationService)
    {
        RuleFor(x => x.Name)
            .NotEmpty()
            .WithMessage(localizationService.GetString("CompanyNameRequired"));
    }
}
```

#### 3. تحديد اللغة في الطلبات:

**Option 1: JWT Token (الأفضل)**
```javascript
// اللغة تُحدد تلقائياً من JWT token
const response = await fetch('/api/companies', {
    headers: {
        'Authorization': 'Bearer ' + token
    }
});
```

**Option 2: Accept-Language Header**
```javascript
const response = await fetch('/api/companies', {
    headers: {
        'Accept-Language': 'ar'
    }
});
```

**Option 3: Query String**
```javascript
const response = await fetch('/api/companies?lang=ar');
```

**Option 4: Cookie**
```javascript
document.cookie = "lang=ar; path=/";
```

### Frontend (React) - الديناميكي

#### 1. استخدام Hook الجديد:

```tsx
import { useLanguage } from '../hooks/useLanguage';

const MyComponent = () => {
    const { 
        currentLanguage, 
        isRTL, 
        changeLanguage, 
        syncWithServer, 
        isLoading 
    } = useLanguage();

    const handleLanguageChange = async () => {
        await changeLanguage('ar', token); // يحدث الخادم أيضاً
    };

    return (
        <div>
            <p>Current Language: {currentLanguage}</p>
            <p>Is RTL: {isRTL ? 'Yes' : 'No'}</p>
            <button 
                onClick={handleLanguageChange}
                disabled={isLoading}
            >
                {isLoading ? 'Updating...' : 'Change to Arabic'}
            </button>
        </div>
    );
};
```

#### 2. استخدام Context API:

```tsx
import { useLanguageContext } from '../contexts/LanguageContext';

const App = () => {
    const { isInitialized } = useLanguageContext();

    if (!isInitialized) {
        return <div>Loading language...</div>;
    }

    return <MainApp />;
};
```

#### 3. مكون تغيير اللغة المحسن:

```tsx
import LanguageSwitcher from '../components/LanguageSwitcher';

const Header = () => {
    return (
        <header>
            <LanguageSwitcher 
                token={userToken} 
                showLoading={true} 
            />
        </header>
    );
};
```

#### 4. مزامنة تلقائية مع الخادم:

```tsx
import LanguageSync from '../components/LanguageSync';

const App = () => {
    return (
        <LanguageProvider token={token}>
            <LanguageSync token={token} />
            <MainApp />
        </LanguageProvider>
    );
};
```

## إضافة رسائل جديدة

### Backend:

1. أضف المفتاح في `SharedResource.en.resx`:
```xml
<data name="NewMessage" xml:space="preserve">
    <value>New message in English</value>
</data>
```

2. أضف الترجمة في `SharedResource.ar.resx`:
```xml
<data name="NewMessage" xml:space="preserve">
    <value>رسالة جديدة بالعربية</value>
</data>
```

3. استخدم في الكود:
```csharp
var message = _localizationService.GetString("NewMessage");
```

### Frontend:

1. أضف المفتاح في `en.json`:
```json
{
  "newSection": {
    "newMessage": "New message in English"
  }
}
```

2. أضف الترجمة في `ar.json`:
```json
{
  "newSection": {
    "newMessage": "رسالة جديدة بالعربية"
  }
}
```

3. استخدم في المكون:
```tsx
const { t } = useTranslation();
const message = t('newSection.newMessage');
```

## إضافة لغة جديدة

### Backend:

1. إنشاء ملف Resource جديد: `SharedResource.fr.resx`
2. تحديث `Program.cs`:
```csharp
var supportedCultures = new[] { "en", "ar", "fr" };
```

### Frontend:

1. إنشاء ملف الترجمة: `fr.json`
2. تحديث `i18n.ts`:
```typescript
import frTranslations from './locales/fr.json';

const resources = {
  en: { translation: enTranslations },
  ar: { translation: arTranslations },
  fr: { translation: frTranslations }
};
```

## أفضل الممارسات

### 1. تسمية المفاتيح:
- استخدم أسماء وصفية: `CompanyNameRequired` بدلاً من `Error1`
- استخدم تسلسل هرمي: `companies.validation.nameRequired`

### 2. الرسائل:
- الإنجليزية: اللغة الأساسية، استخدم مصطلحات تقنية واضحة
- العربية: ترجمة دقيقة مع الحفاظ على المعنى التقني

### 3. الإدخال:
- **مسموح**: الأسماء والبيانات بالعربية
- **غير مسموح**: أسماء الحقول الداخلية، رموز النظام

### 4. التخزين:
- جميع البيانات تُخزن باللغة الأصلية
- اللغة تُخزن كإعداد منفصل للمستخدم

### 5. التحديث الديناميكي:
- استخدم `useLanguage` hook بدلاً من `useTranslation` مباشرة
- استخدم `LanguageProvider` في المستوى الأعلى للتطبيق
- استخدم `LanguageSync` للمزامنة التلقائية
- استخدم `LanguageSwitcher` مع `token` للتحديث الفوري

## اختبار النظام

### Backend Testing:

```bash
# اختبار الترجمة
curl "http://localhost:5000/api/localization/test/CompanyNameRequired"

# تغيير اللغة
curl -X POST "http://localhost:5000/api/localization/change" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{"language": "ar"}'
```

### Frontend Testing:

```javascript
// اختبار تغيير اللغة
const { changeLanguage } = useLanguage();
await changeLanguage('ar', token);
console.log('Language changed successfully');

// اختبار المزامنة
const { syncWithServer } = useLanguage();
const serverLanguage = await syncWithServer(token);
console.log('Server language:', serverLanguage);

// اختبار الترجمة
const { t } = useTranslation();
console.log(t('companies.title')); // 'الشركات'
```

### اختبار المزامنة عبر التبويبات:

1. افتح التطبيق في تبويبين
2. غير اللغة في التبويب الأول
3. تحقق من أن التبويب الثاني يتحدث تلقائياً

## استكشاف الأخطاء

### مشاكل شائعة:

1. **الترجمة لا تظهر**:
   - تحقق من وجود المفتاح في ملفات Resource
   - تحقق من تسجيل LocalizationService

2. **اللغة لا تتغير**:
   - تحقق من JWT token
   - تحقق من Accept-Language header
   - تحقق من LocalizationMiddleware

3. **أخطاء في Frontend**:
   - تحقق من ملفات الترجمة
   - تحقق من تسجيل i18n
   - تحقق من `LanguageProvider` wrapper

4. **المزامنة لا تعمل**:
   - تحقق من صحة الـ token
   - تحقق من API endpoints
   - تحقق من console للـ errors

5. **التحديث الديناميكي لا يعمل**:
   - تحقق من `useLanguage` hook
   - تحقق من `LanguageSync` component
   - تحقق من custom events

## الأدوات المساعدة

### Migration:
```bash
dotnet ef migrations add AddLanguageFieldToUser --project Karam.Infrastructure --startup-project Karam.API
```

### Build:
```bash
dotnet build
```

### Frontend:
```bash
cd karam-frontend
npm install
npm run dev
```

### Testing:
```bash
# اختبار النظام الأساسي
.\test-localization.ps1

# اختبار النظام الديناميكي
.\test-dynamic-localization.ps1
```

## الخلاصة

تم تنفيذ نظام تعدد لغوي ديناميكي شامل ومتكامل يدعم:
- ✅ الإنجليزية كلغة أساسية
- ✅ العربية كلغة ثانية كاملة
- ✅ دعم RTL للعربية
- ✅ JWT integration
- ✅ Frontend & Backend support
- ✅ Validation messages
- ✅ Error messages
- ✅ API responses
- ✅ **تحديث فوري للغة**
- ✅ **مزامنة مع الخادم**
- ✅ **useEffect للاستماع للتغييرات**
- ✅ **Custom Events للتواصل**
- ✅ **Context API لإدارة الحالة**
- ✅ **Loading States و Error Handling**
- ✅ **Cross-tab Synchronization**
- ✅ **Server Synchronization**

النظام الآن يدعم التحديث الديناميكي للغة مع مزامنة فورية مع الخادم وتحديث فوري للواجهة! 🚀 