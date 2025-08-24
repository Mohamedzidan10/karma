# دليل البدء السريع - CI/CD نظام كرم

## 🚀 البدء السريع

### 1. تشغيل البيئة المحلية

```bash
# تشغيل النظام بالكامل
docker-compose up -d

# الوصول للتطبيق
# Frontend: http://localhost:3000
# API: http://localhost:5000
# Database: localhost:1433
```

### 2. اختبار CI/CD

```bash
# اختبار شامل للبنية
.\scripts\test-cicd.ps1

# اختبار بيئة محددة
.\scripts\test-cicd.ps1 -Environment staging

# اختبار سريع (بدون اختبارات الكود)
.\scripts\test-cicd.ps1 -SkipTests
```

### 3. تشغيل البيئات المختلفة

```bash
# البيئة التجريبية
docker-compose -f docker-compose.staging.yml up -d

# بيئة الإنتاج
docker-compose -f docker-compose.production.yml up -d
```

## 📋 المتطلبات الأساسية

- Docker Desktop
- .NET 8 SDK
- Node.js 18+
- PowerShell 7+

## 🔧 الإعداد السريع

### 1. إعداد GitHub Secrets

```yaml
# إضافة هذه الأسرار في GitHub Repository Settings > Secrets
STAGING_DB_PASSWORD: "StagingDB2024!@#$"
PRODUCTION_DB_PASSWORD: "ProductionDB2024!@#$"
PRODUCTION_JWT_SECRET: "SuperSecretKey2024!@#$%^&*()"
REDIS_PASSWORD: "RedisPassword2024!@#$"
ACME_EMAIL: "admin@karam.com"
GRAFANA_PASSWORD: "GrafanaPassword2024!@#$"
```

### 2. إعداد البيئة المحلية

```bash
# نسخ ملفات البيئة
cp .env.example .env

# تعديل المتغيرات حسب الحاجة
# DB_PASSWORD=LocalDB2024!@#$
# JWT_SECRET_KEY=LocalSecretKey2024!@#$%^&*()
```

## 🎯 الملفات المهمة

| الملف | الوصف |
|-------|-------|
| `.github/workflows/ci-cd.yml` | Pipeline الرئيسي |
| `docker-compose.yml` | البيئة المحلية |
| `scripts/test-cicd.ps1` | سكريبت الاختبار |
| `CI_CD_ARCHITECTURE.md` | التوثيق الكامل |

## 🔍 مراقبة النظام

### 1. Prometheus Metrics
```bash
# الوصول لـ Prometheus
http://localhost:9090
```

### 2. Grafana Dashboards
```bash
# الوصول لـ Grafana
http://localhost:3001
# Username: admin
# Password: (من متغير GRAFANA_PASSWORD)
```

### 3. Traefik Dashboard
```bash
# الوصول لـ Traefik
http://localhost:8080
```

## 🚨 التنبيهات المهمة

### 1. فحص حالة الخدمات
```bash
# فحص حالة جميع الخدمات
docker-compose ps

# فحص سجلات خدمة معينة
docker-compose logs karam-api
```

### 2. إعادة تشغيل الخدمات
```bash
# إعادة تشغيل خدمة معينة
docker-compose restart karam-api

# إعادة تشغيل جميع الخدمات
docker-compose restart
```

### 3. تنظيف النظام
```bash
# إيقاف وحذف جميع الحاويات
docker-compose down -v

# حذف الصور غير المستخدمة
docker system prune -a
```

## 📊 اختبارات الأداء

### 1. اختبار API
```bash
# اختبار استجابة API
curl -w "@curl-format.txt" -o /dev/null -s "http://localhost:5000/health"
```

### 2. اختبار قاعدة البيانات
```bash
# فحص اتصال قاعدة البيانات
docker exec karam-sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P $DB_PASSWORD -Q "SELECT 1"
```

### 3. اختبار Redis
```bash
# فحص اتصال Redis
docker exec karam-redis redis-cli ping
```

## 🔒 الأمان

### 1. فحص الثغرات
```bash
# فحص ثغرات .NET
dotnet list package --vulnerable --include-transitive

# فحص ثغرات Frontend
cd karam-frontend && npm audit
```

### 2. فحص الأسرار
```bash
# فحص الأسرار في الكود
grep -r "password\|secret\|key\|token" . --exclude-dir=node_modules --exclude-dir=bin --exclude-dir=obj
```

## 📝 السجلات

### 1. سجلات التطبيق
```bash
# سجلات API
docker-compose logs karam-api

# سجلات Frontend
docker-compose logs karam-frontend

# سجلات قاعدة البيانات
docker-compose logs sqlserver
```

### 2. سجلات النظام
```bash
# سجلات Nginx
docker-compose logs nginx

# سجلات Traefik
docker-compose logs traefik
```

## 🆘 استكشاف الأخطاء

### 1. مشاكل الاتصال
```bash
# فحص الشبكة
docker network ls
docker network inspect karam-network

# فحص البورتات
netstat -an | findstr "3000\|5000\|1433"
```

### 2. مشاكل الذاكرة
```bash
# فحص استخدام الذاكرة
docker stats

# تنظيف الذاكرة
docker system prune -a --volumes
```

### 3. مشاكل قاعدة البيانات
```bash
# فحص حالة قاعدة البيانات
docker exec karam-sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P $DB_PASSWORD -Q "SELECT name, state_desc FROM sys.databases"
```

## 📞 الدعم

### 1. المشاكل الشائعة

**المشكلة**: الخدمات لا تبدأ
```bash
# الحل: فحص السجلات
docker-compose logs

# الحل: إعادة بناء الصور
docker-compose build --no-cache
```

**المشكلة**: بطء في الاستجابة
```bash
# الحل: فحص الموارد
docker stats

# الحل: زيادة الذاكرة في docker-compose.yml
```

**المشكلة**: مشاكل في قاعدة البيانات
```bash
# الحل: إعادة تهيئة قاعدة البيانات
docker-compose down -v
docker-compose up -d
```

### 2. الحصول على المساعدة

- 📖 راجع `CI_CD_ARCHITECTURE.md` للتوثيق الكامل
- 🐛 أبلغ عن المشاكل في GitHub Issues
- 💬 تواصل مع فريق التطوير

## 🎉 الخلاصة

هذا الدليل يوفر كل ما تحتاجه للبدء مع بنية CI/CD لنظام كرم:

✅ **تشغيل سريع** للبيئة المحلية  
✅ **اختبارات شاملة** للبنية  
✅ **مراقبة مستمرة** للنظام  
✅ **أمان محسن** مع فحص الثغرات  
✅ **أداء محسن** مع تحميل متوازن  
✅ **استكشاف أخطاء** شامل  

ابدأ الآن واستمتع بنظام مستقر وآمن! 🚀 