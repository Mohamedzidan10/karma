# بنية CI/CD - نظام كرم

## نظرة عامة

تم إعداد بنية CI/CD مستقرة وشاملة لنظام كرم باستخدام GitHub Actions و Docker و Kubernetes. البنية مصممة لتوفير:

- ✅ **التكامل المستمر** - اختبارات تلقائية لكل تغيير
- ✅ **النشر المستمر** - نشر تلقائي للبيئات المختلفة
- ✅ **الأمان** - فحص الثغرات والتحقق من الأمان
- ✅ **المراقبة** - مراقبة شاملة للأداء والصحة
- ✅ **النسخ الاحتياطي** - نسخ احتياطية تلقائية
- ✅ **الاسترداد** - إمكانية الاسترداد السريع

## الملفات الرئيسية

### 1. ملفات CI/CD

| الملف | الوصف |
|-------|-------|
| `.github/workflows/ci-cd.yml` | Pipeline الرئيسي للتكامل والنشر |
| `.github/workflows/security-scan.yml` | فحص الأمان والثغرات |
| `.github/workflows/deployment.yml` | نشر مخصص للبيئات |
| `.github/workflows/backup.yml` | النسخ الاحتياطي التلقائي |

### 2. ملفات Docker

| الملف | الوصف |
|-------|-------|
| `docker-compose.yml` | البيئة المحلية |
| `docker-compose.staging.yml` | البيئة التجريبية |
| `docker-compose.production.yml` | بيئة الإنتاج |
| `Karam.API/Dockerfile` | صورة API |
| `karam-frontend/Dockerfile` | صورة Frontend |

### 3. ملفات المراقبة

| الملف | الوصف |
|-------|-------|
| `monitoring/prometheus.yml` | تكوين Prometheus |
| `monitoring/alerts.yml` | قواعد التنبيهات |
| `nginx/nginx.conf` | تكوين Nginx |

## مراحل CI/CD

### 1. فحص الكود والجودة

```yaml
code-quality:
  - فحص تنسيق الكود
  - تحليل الثغرات في الحزم
  - فحص الأمان الأساسي
  - Linting للـ Frontend
```

### 2. اختبارات الواجهة الخلفية

```yaml
backend-tests:
  - اختبارات الوحدات مع تغطية الكود
  - اختبارات التكامل مع قاعدة البيانات
  - اختبارات الأداء
  - رفع نتائج الاختبارات
```

### 3. اختبارات الواجهة الأمامية

```yaml
frontend-tests:
  - Linting و Type Checking
  - اختبارات الوحدات
  - بناء الإنتاج
  - رفع الملفات المبنية
```

### 4. فحص الأمان

```yaml
security-scan:
  - فحص ثغرات الحزم
  - OWASP Dependency Check
  - Trivy vulnerability scanner
  - فحص الثغرات في Frontend
```

### 5. بناء Docker Images

```yaml
docker-build:
  - بناء صور متعددة المنصات
  - رفع الصور إلى Registry
  - إدارة الـ Tags
  - Cache optimization
```

### 6. النشر

```yaml
deploy-staging:
  - نشر البيئة التجريبية
  - اختبارات Smoke
  - فحوصات الصحة

deploy-production:
  - نشر الإنتاج
  - فحوصات الصحة الشاملة
  - اختبارات الأداء
```

## البيئات المدعومة

### 1. البيئة المحلية (Local)

```bash
# تشغيل البيئة المحلية
docker-compose up -d

# الوصول للتطبيق
# Frontend: http://localhost:3000
# API: http://localhost:5000
# Database: localhost:1433
```

### 2. البيئة التجريبية (Staging)

```bash
# تشغيل البيئة التجريبية
docker-compose -f docker-compose.staging.yml up -d

# الوصول للتطبيق
# Frontend: http://localhost:3001
# API: http://localhost:5001
# Database: localhost:1434
# Traefik Dashboard: http://localhost:8080
```

### 3. بيئة الإنتاج (Production)

```bash
# تشغيل بيئة الإنتاج
docker-compose -f docker-compose.production.yml up -d

# الوصول للتطبيق
# Frontend: https://karam.com
# API: https://api.karam.com
# Grafana: http://localhost:3001
# Prometheus: http://localhost:9090
```

## الميزات الأمنية

### 1. فحص الثغرات

- **OWASP Dependency Check**: فحص ثغرات الحزم
- **Trivy**: فحص ثغرات الصور
- **npm audit**: فحص ثغرات Frontend
- **dotnet list package**: فحص ثغرات .NET

### 2. حماية التطبيق

- **Rate Limiting**: حماية من الهجمات
- **CORS**: حماية من الطلبات غير المصرح بها
- **Security Headers**: رؤوس أمان إضافية
- **SSL/TLS**: تشفير الاتصالات

### 3. إدارة الأسرار

```yaml
# متغيرات البيئة المحمية
STAGING_DB_PASSWORD: ${{ secrets.STAGING_DB_PASSWORD }}
PRODUCTION_DB_PASSWORD: ${{ secrets.PRODUCTION_DB_PASSWORD }}
PRODUCTION_JWT_SECRET: ${{ secrets.PRODUCTION_JWT_SECRET }}
REDIS_PASSWORD: ${{ secrets.REDIS_PASSWORD }}
```

## المراقبة والتنبيهات

### 1. Prometheus Metrics

```yaml
# المقاييس المجمعة
- http_requests_total
- http_request_duration_seconds
- database_connections
- redis_memory_usage
- container_health
```

### 2. Grafana Dashboards

- **System Overview**: نظرة عامة على النظام
- **API Performance**: أداء API
- **Database Metrics**: مقاييس قاعدة البيانات
- **Security Alerts**: تنبيهات الأمان

### 3. قواعد التنبيهات

```yaml
# أمثلة على التنبيهات
- KaramAPIDown: API متوقف
- HighCPUUsage: استخدام عالي للمعالج
- HighFailedLoginAttempts: محاولات تسجيل فاشلة كثيرة
- SSLCertificateExpiring: شهادة SSL منتهية الصلاحية
```

## النسخ الاحتياطي

### 1. نسخ احتياطية تلقائية

```yaml
# جدولة النسخ الاحتياطية
schedule:
  - cron: '0 3 * * *'  # يومياً في الساعة 3 صباحاً

# ما يتم نسخه احتياطياً
- قاعدة البيانات
- سجلات التطبيق
- ملفات التكوين
- ملفات CI/CD
```

### 2. إدارة النسخ الاحتياطية

- **الاحتفاظ**: 30 يوم للبيانات، 90 يوم للتكوين
- **الضغط**: ضغط تلقائي للملفات
- **التنظيف**: حذف الملفات القديمة تلقائياً
- **الاسترداد**: إجراءات استرداد موثقة

## الأداء والتحسين

### 1. تحسين Docker

```dockerfile
# Multi-stage builds
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final

# Layer caching
COPY ["*.csproj", "./"]
RUN dotnet restore

# Security
RUN adduser --system --uid 1001 dotnet
USER dotnet
```

### 2. تحسين Nginx

```nginx
# Load balancing
upstream karam_api {
    least_conn;
    server karam-api:80 max_fails=3 fail_timeout=30s;
}

# Gzip compression
gzip on;
gzip_types text/plain text/css application/json;

# Rate limiting
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
```

### 3. تحسين قاعدة البيانات

```yaml
# SQL Server optimization
- Connection pooling
- Query optimization
- Index management
- Backup strategies
```

## إجراءات الطوارئ

### 1. Rollback تلقائي

```yaml
rollback:
  triggers:
    - deployment failure
    - health check failure
    - performance degradation
  
  actions:
    - stop new deployment
    - restore previous version
    - notify team
```

### 2. استرداد البيانات

```bash
# استرداد قاعدة البيانات
docker run --rm \
  -v $(pwd)/backups:/backups \
  mcr.microsoft.com/mssql-tools:latest \
  /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P $PASSWORD \
  -Q "RESTORE DATABASE [KaramDB] FROM DISK = '/backups/backup.bak'"
```

### 3. إجراءات الطوارئ

1. **تحديد المشكلة**: تحليل السجلات والمقاييس
2. **إيقاف النشر**: منع النشرات الجديدة
3. **Rollback**: العودة للإصدار السابق
4. **الإصلاح**: إصلاح المشكلة
5. **الاختبار**: اختبار الإصلاح
6. **إعادة النشر**: نشر الإصلاح

## أفضل الممارسات

### 1. إدارة الكود

- ✅ استخدام Feature Branches
- ✅ Code Review إلزامي
- ✅ اختبارات شاملة
- ✅ توثيق التغييرات

### 2. إدارة البيئات

- ✅ فصل البيئات بشكل واضح
- ✅ إدارة الأسرار بشكل آمن
- ✅ مراقبة مستمرة
- ✅ نسخ احتياطية منتظمة

### 3. الأمان

- ✅ فحص الثغرات المستمر
- ✅ تحديث الحزم بانتظام
- ✅ مراقبة محاولات الاختراق
- ✅ تشفير البيانات الحساسة

### 4. الأداء

- ✅ تحسين الصور
- ✅ استخدام Cache
- ✅ مراقبة الموارد
- ✅ تحسين الاستعلامات

## المراقبة والتحليلات

### 1. مقاييس الأداء

- **Response Time**: وقت الاستجابة
- **Throughput**: معدل الطلبات
- **Error Rate**: معدل الأخطاء
- **Resource Usage**: استخدام الموارد

### 2. سجلات النظام

- **Application Logs**: سجلات التطبيق
- **Access Logs**: سجلات الوصول
- **Error Logs**: سجلات الأخطاء
- **Security Logs**: سجلات الأمان

### 3. التنبيهات

- **Critical**: مشاكل حرجة تتطلب تدخل فوري
- **Warning**: مشاكل تحتاج مراقبة
- **Info**: معلومات مهمة

## الخلاصة

بنية CI/CD المطورة توفر:

🎯 **استقرار عالي** مع إجراءات Rollback تلقائية
🔒 **أمان شامل** مع فحص مستمر للثغرات
📊 **مراقبة شاملة** مع تنبيهات ذكية
⚡ **أداء محسن** مع تحميل متوازن
🔄 **نسخ احتياطية** تلقائية مع استرداد سريع
🚀 **نشر سريع** مع اختبارات شاملة

هذه البنية تضمن تشغيل نظام كرم بشكل مستقر وآمن ومتوفر على مدار الساعة. 