# EmailJS Setup Guide (FREE Email Service)

## Why EmailJS?
- ✅ **Completely FREE** - No payment required
- ✅ **Works in Flutter Web** - No socket constructor errors
- ✅ **Easy Setup** - Simple configuration
- ✅ **Reliable** - Used by thousands of developers

## Setup Steps

### 1. Create EmailJS Account
1. Go to [EmailJS.com](https://www.emailjs.com/)
2. Sign up for a free account
3. Verify your email address

### 2. Add Email Service
1. In EmailJS dashboard, go to "Email Services"
2. Click "Add New Service"
3. Choose "Gmail" or "Custom SMTP"
4. Configure with your Gmail credentials:
   - **Email**: Reebaikrox@gmail.com
   - **Password**: Your Gmail app password (hueb fbwr clnh wayn)
5. Save the service and note the **Service ID**

### 3. Create Email Template
1. Go to "Email Templates"
2. Click "Create New Template"
3. Use this template:

```html
<!DOCTYPE html>
<html>
<head>
    <title>{{subject}}</title>
</head>
<body>
    <h2>{{subject}}</h2>
    <p>{{message}}</p>
    <hr>
    <p><small>Sent by {{from_name}}</small></p>
</body>
</html>
```

4. Save the template and note the **Template ID**

### 4. Get Your User ID
1. Go to "Account" → "API Keys"
2. Copy your **Public Key** (this is your User ID)

### 5. Update Flutter App
Replace the placeholder values in `app/lib/services/email_service.dart`:

```dart
static const String _emailjsServiceId = 'YOUR_SERVICE_ID'; // From step 2
static const String _emailjsTemplateId = 'YOUR_TEMPLATE_ID'; // From step 3
static const String _emailjsUserId = 'YOUR_USER_ID'; // From step 4
```

### 6. Test Email Service
1. Run your Flutter app
2. Log in as admin
3. Click the email icon to test
4. Click the security icon to validate

## EmailJS Free Plan Limits
- **200 emails per month** - Perfect for testing and small projects
- **No credit card required**
- **No expiration**

## Troubleshooting

### Common Issues:
1. **"Service not found"** - Check your Service ID
2. **"Template not found"** - Check your Template ID  
3. **"User not found"** - Check your User ID
4. **"Authentication failed"** - Verify Gmail app password

### Gmail App Password Setup:
1. Go to Google Account settings
2. Enable 2-factor authentication
3. Generate app password for "Mail"
4. Use this password in EmailJS service

## Benefits Over Firebase Cloud Functions
- ✅ **No payment required**
- ✅ **No deployment needed**
- ✅ **Works immediately**
- ✅ **Free tier available**
- ✅ **Simple setup**

## Next Steps
After setting up EmailJS:
1. Update the constants in `email_service.dart`
2. Test the email functionality
3. Your app will now send emails for:
   - New user registration notifications
   - Registration pending emails
   - Account approval/rejection emails
   - Account deletion emails 