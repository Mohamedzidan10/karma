# 🚀 دليل النشر الاحترافي - Karam

دليل شامل للنشر الاحترافي باستخدام Docker + Nginx + CDN مع مراقبة متقدمة.

## 📋 جدول المحتويات

1. [المتطلبات الأساسية](#المتطلبات-الأساسية)
2. [إعداد البيئة المحلية](#إعداد-البيئة-المحلية)
3. [النشر على الخادم](#النشر-على-الخادم)
4. [إعداد CDN](#إعداد-cdn)
5. [إعداد SSL](#إعداد-ssl)
6. [المراقبة والتنبيهات](#المراقبة-والتنبيهات)
7. [الصيانة والتحديث](#الصيانة-والتحديث)
8. [استكشاف الأخطاء](#استكشاف-الأخطاء)

## 🔧 المتطلبات الأساسية

### البرامج المطلوبة
- **Docker** 24.0+ و **Docker Compose** 2.20+
- **PowerShell** 7.0+ (للسكربتات)
- **Git** (لإدارة النسخ)
- **curl** (للاختبارات)

### المتطلبات النظام
- **الذاكرة**: 4GB على الأقل (8GB مفضل)
- **القرص الصلب**: 20GB مساحة فارغة
- **المعالج**: 2 نواة على الأقل
- **الشبكة**: اتصال مستقر بالإنترنت

### الخدمات الخارجية
- **Cloudflare** account (للـ CDN)
- **Domain** مسجل ومُحول لـ Cloudflare
- **SMTP Server** (للإشعارات)

## 🏠 إعداد البيئة المحلية

### 1. إعداد متغيرات البيئة

```powershell
# نسخ ملف الإعدادات المثال
Copy-Item "env.production.example" ".env.production"

# تحرير الإعدادات
notepad .env.production
```

**الإعدادات المطلوبة:**
```env
# قاعدة البيانات
POSTGRES_DB=karam_production
POSTGRES_USER=karam_admin
POSTGRES_PASSWORD=كلمة_مرور_قوية_هنا

# JWT Security
JWT_SECRET_KEY=مفتاح_JWT_آمن_هنا

# النطاقات
NEXT_PUBLIC_API_URL=https://api.yourdomain.com
NEXT_PUBLIC_APP_URL=https://yourdomain.com

# Cloudflare
CLOUDFLARE_API_TOKEN=your_cloudflare_token
CLOUDFLARE_ZONE_ID=your_zone_id

# SSL
SSL_EMAIL=admin@yourdomain.com
SSL_DOMAIN=yourdomain.com
```

### 2. اختبار محلي

```powershell
# تشغيل الاختبار الشامل
./scripts/test-complete-setup.ps1

# بناء واختبار الصور
docker-compose -f docker-compose.production.yml build
docker-compose -f docker-compose.production.yml up -d database redis
docker-compose -f docker-compose.production.yml up -d api frontend
docker-compose -f docker-compose.production.yml up -d nginx
```

### 3. اختبار الوظائف

```powershell
# اختبار API
curl http://localhost/api/health

# اختبار Frontend
curl http://localhost

# اختبار قاعدة البيانات
docker-compose -f docker-compose.production.yml exec database pg_isready -U karam_admin
```

## 🌍 النشر على الخادم

### 1. إعداد الخادم

```bash
# تحديث النظام
sudo apt update && sudo apt upgrade -y

# تثبيت Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# تثبيت Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# تسجيل الخروج والدخول مرة أخرى
logout
```

### 2. نقل الملفات

```powershell
# ضغط المشروع
tar -czf karam-deployment.tar.gz --exclude=node_modules --exclude=bin --exclude=obj .

# نقل للخادم (استبدل server-ip)
scp karam-deployment.tar.gz user@server-ip:/home/user/

# على الخادم
ssh user@server-ip
cd /home/user
tar -xzf karam-deployment.tar.gz
```

### 3. تشغيل سكربت النشر

```powershell
# النشر التلقائي الكامل
./scripts/deploy-production.ps1 -Domain "yourdomain.com" -Email "admin@yourdomain.com"

# أو النشر المخصص
./scripts/deploy-production.ps1 `
    -Domain "yourdomain.com" `
    -Email "admin@yourdomain.com" `
    -Registry "your-registry.com/karam" `
    -Version "v1.0.0" `
    -EnableSecurity `
    -EnableCaching
```

## 🌐 إعداد CDN

### 1. إعداد Cloudflare تلقائياً

```powershell
./scripts/setup-cdn.ps1 `
    -Domain "yourdomain.com" `
    -CloudflareApiToken "your_api_token" `
    -ZoneId "your_zone_id" `
    -OriginServer "your_server_ip" `
    -EnableSecurity `
    -EnableCaching
```

### 2. التحقق من إعدادات DNS

في لوحة تحكم Cloudflare، تأكد من:
- ✅ **A Record**: `@` → `server_ip` (Proxied)
- ✅ **A Record**: `www` → `server_ip` (Proxied)
- ✅ **A Record**: `api` → `server_ip` (Proxied)
- ✅ **SSL/TLS**: Full (strict)

### 3. قواعد الصفحات

سيتم إنشاؤها تلقائياً:
- **API Routes**: تخطي Cache
- **Static Assets**: Cache لمدة سنة
- **Images**: Cache لمدة شهر

## 🔒 إعداد SSL

### تلقائي مع Let's Encrypt

```powershell
# إدرج في سكربت النشر
./scripts/deploy-production.ps1 -Domain "yourdomain.com" -Email "admin@yourdomain.com"
```

### يدوي

```bash
# تثبيت Certbot
sudo apt install snapd
sudo snap install core; sudo snap refresh core
sudo snap install --classic certbot

# الحصول على شهادة
sudo certbot certonly --standalone -d yourdomain.com -d www.yourdomain.com -d api.yourdomain.com

# نسخ الشهادات
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem ./ssl/cert.pem
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem ./ssl/key.pem
sudo chown $USER:$USER ./ssl/*.pem
```

### تجديد تلقائي

```bash
# إضافة cron job للتجديد
sudo crontab -e

# أضف هذا السطر
0 3 * * * certbot renew --quiet && docker-compose -f /path/to/docker-compose.production.yml restart nginx
```

## 📊 المراقبة والتنبيهات

### 1. تفعيل المراقبة

```powershell
# بدء خدمات المراقبة
docker-compose -f docker-compose.production.yml --profile monitoring up -d
```

### 2. الوصول للوحات المراقبة

- **Grafana**: `http://your-domain:3001`
  - المستخدم: `admin`
  - كلمة المرور: من `.env.production`

- **Prometheus**: `http://your-domain:9090`

### 3. إعداد التنبيهات

```bash
# تحرير قواعد التنبيهات
nano monitoring/alerts-production.yml

# إعادة تحميل التكوين
docker-compose -f docker-compose.production.yml exec prometheus curl -X POST http://localhost:9090/-/reload
```

### 4. التنبيهات عبر Slack/Teams

```yaml
# في alertmanager.yml
route:
  receiver: 'slack-notifications'

receivers:
  - name: 'slack-notifications'
    slack_configs:
      - api_url: 'YOUR_SLACK_WEBHOOK_URL'
        channel: '#alerts'
        title: 'Karam Alert'
```

## 🔄 الصيانة والتحديث

### النسخ الاحتياطية

```bash
# نسخة احتياطية يومية
#!/bin/bash
BACKUP_DIR="/backups/$(date +%Y-%m-%d)"
mkdir -p $BACKUP_DIR

# نسخ قاعدة البيانات
docker-compose exec -T database pg_dump -U karam_admin karam_production > $BACKUP_DIR/database.sql

# نسخ الملفات المهمة
cp -r uploads $BACKUP_DIR/
cp .env.production $BACKUP_DIR/

# ضغط وحفظ
tar -czf $BACKUP_DIR.tar.gz $BACKUP_DIR
rm -rf $BACKUP_DIR

# حذف النسخ الأقدم من 30 يوم
find /backups -name "*.tar.gz" -mtime +30 -delete
```

### التحديث

```powershell
# إيقاف الخدمات
docker-compose -f docker-compose.production.yml down

# سحب التحديثات
git pull origin main

# بناء الصور الجديدة
docker-compose -f docker-compose.production.yml build --no-cache

# بدء الخدمات
docker-compose -f docker-compose.production.yml up -d

# اختبار الوظائف
./scripts/test-deployment.ps1
```

### مراقبة الأداء

```bash
# مراقبة الموارد
docker stats

# مراقبة السجلات
docker-compose -f docker-compose.production.yml logs -f

# فحص صحة الخدمات
docker-compose -f docker-compose.production.yml ps
```

## 🔍 استكشاف الأخطاء

### مشاكل شائعة وحلولها

#### 1. فشل في بدء الحاويات

```bash
# فحص السجلات
docker-compose -f docker-compose.production.yml logs service_name

# فحص حالة الحاويات
docker ps -a

# إعادة بناء الصور
docker-compose -f docker-compose.production.yml build --no-cache service_name
```

#### 2. مشاكل قاعدة البيانات

```bash
# اختبار الاتصال
docker-compose -f docker-compose.production.yml exec database pg_isready -U karam_admin

# فحص السجلات
docker-compose -f docker-compose.production.yml logs database

# إعادة تشغيل قاعدة البيانات
docker-compose -f docker-compose.production.yml restart database
```

#### 3. مشاكل SSL

```bash
# اختبار الشهادة
openssl s_client -connect yourdomain.com:443 -servername yourdomain.com

# فحص صلاحية الشهادة
openssl x509 -in ssl/cert.pem -text -noout

# تجديد الشهادة
sudo certbot renew --force-renewal
```

#### 4. مشاكل الأداء

```bash
# مراقبة استخدام الموارد
htop
docker stats

# فحص مساحة القرص
df -h

# تنظيف Docker
docker system prune -a
```

### أوامر مفيدة للتشخيص

```bash
# فحص شامل للنظام
./scripts/system-check.ps1

# اختبار الشبكة
curl -I https://yourdomain.com
curl -I https://api.yourdomain.com/health

# فحص DNS
nslookup yourdomain.com
dig yourdomain.com

# اختبار الأداء
ab -n 100 -c 10 https://yourdomain.com/
```

## 📞 الدعم والمساعدة

### الموارد المفيدة
- [Docker Documentation](https://docs.docker.com/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [Cloudflare Documentation](https://developers.cloudflare.com/)
- [Prometheus Documentation](https://prometheus.io/docs/)

### معلومات الاتصال
- **الدعم التقني**: support@karam.com
- **التوثيق**: https://docs.karam.com
- **المجتمع**: https://community.karam.com

---

## 🎉 تهانينا!

تم نشر تطبيق Karam بنجاح مع:
- ✅ **أداء عالي** مع Next.js و .NET
- ✅ **أمان متقدم** مع SSL و WAF
- ✅ **مراقبة شاملة** مع Prometheus و Grafana
- ✅ **CDN عالمي** مع Cloudflare
- ✅ **نسخ احتياطية** تلقائية
- ✅ **تحديثات آمنة** مع Zero Downtime

تطبيقك الآن جاهز لاستقبال المستخدمين! 🚀