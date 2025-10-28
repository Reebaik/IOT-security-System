# EmailJS Template Configuration Check

## The Issue
The error "The recipients address is empty" (422) means your EmailJS template expects specific parameter names that we're not providing correctly.

## How to Check Your Template

### 1. Go to EmailJS Dashboard
1. Visit [EmailJS.com](https://www.emailjs.com/)
2. Log in to your account
3. Go to "Email Templates"

### 2. Find Your Template
1. Look for template ID: `template_wsdw7bb`
2. Click on it to edit

### 3. Check Template Variables
In your template, look for variables like:
- `{{to_email}}` or `{{email}}` - for recipient email
- `{{to_name}}` or `{{name}}` - for recipient name
- `{{subject}}` - for email subject
- `{{message}}` or `{{content}}` - for email content

### 4. Common Template Variable Names
EmailJS templates commonly use these variable names:

**For Recipient Email:**
- `{{to_email}}`
- `{{email}}`
- `{{user_email}}`
- `{{recipient_email}}`

**For Recipient Name:**
- `{{to_name}}`
- `{{name}}`
- `{{user_name}}`
- `{{recipient_name}}`

**For Email Content:**
- `{{message}}`
- `{{content}}`
- `{{body}}`
- `{{text}}`

## Quick Fix Options

### Option 1: Update Template Variables
If your template uses different variable names, update the Flutter code to match.

### Option 2: Update EmailJS Template
Change your template to use these standard variable names:
```html
<!DOCTYPE html>
<html>
<head>
    <title>{{subject}}</title>
</head>
<body>
    <h2>{{subject}}</h2>
    <p>Hello {{to_name}},</p>
    <p>{{message}}</p>
    <hr>
    <p><small>Sent by {{from_name}}</small></p>
</body>
</html>
```

### Option 3: Check Template Settings
1. In EmailJS dashboard, go to your template
2. Check if there are any required fields
3. Make sure the template is properly configured

## Next Steps
1. Check your template variables
2. Let me know what variable names your template uses
3. I'll update the Flutter code to match your template

## Alternative: Create New Template
If the current template is causing issues, create a new one with this simple structure:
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
    <p><small>From: {{from_name}}</small></p>
</body>
</html>
```

Then update the template ID in the Flutter code. 