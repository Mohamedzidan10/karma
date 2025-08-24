# 🧪 دليل الاختبار المحلي - نظام Karam

## 📋 ملخص سريع

قبل نشر التطبيق على السيرفر، اختبر كل شيء محلياً لضمان سلامة العملية.

## 🚀 الطرق المتاحة للاختبار المحلي

### **1. الاختبار السريع الأساسي**
```bash
# اختبار شامل لجميع المكونات
.\scripts\test-cicd.ps1 -Environment local

# اختبار محاكاة البيئة الإنتاجية
.\scripts\test-cicd.ps1 -Environment production -SkipTests
```

### **2. الاختبار المتخصص للنشر**
```bash
# اختبار شامل لسكربت النشر محلياً
.\scripts\test-deployment-locally.ps1

# اختبار مع تفاصيل إضافية
.\scripts\test-deployment-locally.ps1 -Verbose

# اختبار سكربت النشر الإنتاجي
.\scripts\test-deployment-locally.ps1 -TestProduction

# الاحتفاظ بالموارد بعد الاختبار للمراجعة
.\scripts\test-deployment-locally.ps1 -SkipCleanup
```

### **3. الاختبار اليدوي المرحلي**

#### أ) اختبار البناء والتكامل
```bash
# 1. بناء وتشغيل البيئة المحلية
docker-compose up -d

# 2. اختبار الوصول
# Frontend: http://localhost:3000
# API: http://localhost:5000
# Database: localhost:1433

# 3. تشغيل الاختبارات
dotnet test Karam.Tests
dotnet test Karam.IntegrationTests
```

#### ب) محاكاة البيئة الإنتاجية
```bash
# 1. إنشاء ملف البيئة للاختبار
cp test-environment.env .env.production

# 2. تشغيل البيئة الإنتاجية محلياً
docker-compose -f docker-compose.production.yml up -d

# 3. اختبار مع المراقبة
docker-compose -f docker-compose.production.yml --profile monitoring up -d
```

#### ج) اختبار سكربت النشر بأمان
```bash
# 1. اختبار بدون SSL وبدون نسخ احتياطي
.\scripts\deploy-production.ps1 -Domain localhost -SkipSSL -SkipBackup -Force

# 2. مراقبة السجلات
docker-compose -f docker-compose.production.yml logs -f

# 3. اختبار الخدمات
curl http://localhost/api/health
curl http://localhost
```

## 🛡️ اختبارات الأمان والجودة

### فحص الثغرات الأمنية
```bash
# فحص حزم .NET
dotnet list package --vulnerable --include-transitive

# فحص Frontend
cd karam-frontend
npm audit --audit-level=moderate
```

### فحص جودة الكود
```bash
# لوحة جودة شاملة  
.\scripts\frontend-quality-check.ps1

# اختبارات محسنة
.\scripts\run-enhanced-tests.ps1
```

## 📊 نقاط الفحص المهمة

### ✅ قائمة التحقق قبل النشر

- [ ] **البناء**: جميع المشاريع تبنى بنجاح
- [ ] **الاختبارات**: جميع اختبارات الوحدة والتكامل تنجح
- [ ] **الأمان**: لا توجد ثغرات حرجة
- [ ] **الأداء**: أوقات الاستجابة مقبولة (< 1 ثانية)
- [ ] **قاعدة البيانات**: الاتصال والمهاجرات تعمل
- [ ] **Docker**: جميع الصور تبنى وتشتغل
- [ ] **النسخ الاحتياطي**: آلية النسخ والاستعادة تعمل
- [ ] **SSL**: الشهادات (حتى لو ذاتية التوقيع) تعمل
- [ ] **المراقبة**: Prometheus و Grafana تعملان
- [ ] **الشبكات**: جميع الخدمات تتصل ببعض

### 🎯 اختبارات التحميل
```bash
# اختبار تحميل بسيط
.\scripts\test-cicd.ps1 -Environment local

# اختبار تحميل متقدم مع K6
docker-compose -f docker-compose.production.yml --profile testing up k6
```

## 🐛 استكشاف الأخطاء الشائعة

### مشاكل Docker
```bash
# إعادة تشغيل Docker
docker system prune -a --volumes

# فحص الموارد
docker system df
docker stats
```

### مشاكل قاعدة البيانات
```bash
# فحص اتصال قاعدة البيانات
docker-compose exec database pg_isready -U karam_user

# عرض السجلات
docker-compose logs database
```

### مشاكل الشبكة
```bash
# فحص المنافذ المشغولة
netstat -ano | findstr :80
netstat -ano | findstr :443
netstat -ano | findstr :5432

# إيقاف الخدمات المتضاربة
net stop iisadmin
net stop w3svc
```

## 📈 مراقبة الأداء

### مؤشرات الأداء المهمة
- **وقت الاستجابة**: < 1000ms للـ API
- **استخدام الذاكرة**: < 1GB لكل خدمة  
- **استخدام CPU**: < 50% في الحالة العادية
- **مساحة القرص**: < 80% ممتلئ

### أدوات المراقبة
```bash
# Grafana Dashboard
http://localhost:3001

# Prometheus Metrics  
http://localhost:9090

# مراقبة Docker
docker stats

# مراقبة النظام
Get-Counter "\Processor(_Total)\% Processor Time"
Get-Counter "\Memory\Available MBytes"
```

## 🎯 السيناريوهات المتقدمة

### اختبار استعادة الكارثة
```bash
# 1. إنشاء نسخة احتياطية
.\scripts\test-deployment-locally.ps1

# 2. محاكاة عطل
docker-compose -f docker-compose.production.yml stop

# 3. استعادة من النسخ الاحتياطي
# (تفاصيل في سكربت الاختبار)
```

### اختبار التحديث التصاعدي
```bash
# 1. نشر الإصدار الحالي
docker-compose -f docker-compose.production.yml up -d

# 2. بناء إصدار جديد
docker build -t karam-api:v2 -f Karam.API/Dockerfile .

# 3. تحديث تدريجي
docker-compose -f docker-compose.production.yml up -d --no-deps api
```

---

## 🚨 تحذيرات مهمة

⚠️ **لا تنس**:
- احفظ نسخة احتياطية قبل أي نشر
- اختبر في بيئة مشابهة للإنتاج قدر الإمكان
- راقب استخدام الموارد أثناء الاختبار  
- اختبر سيناريوهات الفشل والاستعادة

🎉 **بعد نجاح جميع الاختبارات المحلية**:
```bash
# يمكنك تشغيل النشر الإنتاجي بثقة
.\scripts\deploy-production.ps1 -Domain your-domain.com -Email admin@your-domain.com
```

---

💡 **نصائح إضافية**:
- استخدم `-Verbose` لمزيد من التفاصيل
- استخدم `-SkipCleanup` للاحتفاظ بالموارد للمراجعة
- راقب سجلات النظام أثناء الاختبار
- اختبر مع بيانات حقيقية (غير حساسة) قدر الإمكان