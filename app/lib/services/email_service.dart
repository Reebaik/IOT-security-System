import 'package:http/http.dart' as http;
import 'dart:convert';

class EmailService {
  static const String _adminEmail = 'reebaikrox@gmail.com'; // Admin email address
  
  // EmailJS configuration (free service)
  static const String _emailjsServiceId = 'service_1nzny1g'; // Replace with your EmailJS service ID
  static const String _emailjsTemplateId = 'template_wsdw7bb'; // Replace with your EmailJS template ID
  static const String _emailjsUserId = 'YGqEPvBKXw1c9Bkeu'; // Replace with your EmailJS user ID
  static const String _emailjsUrl = 'https://api.emailjs.com/api/v1.0/email/send';

  static Future<bool> sendEmail({
    required String to,
    required String subject,
    required String text,
  }) async {
    try {
      print('=== EMAIL DEBUG START ===');
      print('Attempting to send email to: $to');
      print('Subject: $subject');
      print('Using EmailJS service ID: $_emailjsServiceId');
      print('Using EmailJS template ID: $_emailjsTemplateId');
      print('Using EmailJS user ID: $_emailjsUserId');
      
      // Try different parameter names that EmailJS templates commonly expect
      final requestBody = {
        'service_id': _emailjsServiceId,
        'template_id': _emailjsTemplateId,
        'user_id': _emailjsUserId,
        'template_params': {
          'to_email': to,
          'email': to, // Alternative parameter name
          'to_name': to.split('@')[0],
          'name': to.split('@')[0], // Alternative parameter name
          'subject': subject,
          'message': text,
          'content': text, // Alternative parameter name
          'from_name': 'IoT Security System',
          'reply_to': _adminEmail,
        },
      };
      
      print('Request body: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse(_emailjsUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Response headers: ${response.headers}');

      if (response.statusCode == 200) {
        print('✅ Email sent successfully!');
        print('=== EMAIL DEBUG END ===');
        return true;
      } else {
        print('❌ Email sending failed. Status: ${response.statusCode}, Body: ${response.body}');
        print('=== EMAIL DEBUG END ===');
        return false;
      }
    } catch (e) {
      print('❌ Email sending failed. Error details: $e');
      print('Error type: ${e.runtimeType}');
      print('=== EMAIL DEBUG END ===');
      return false;
    }
  }

  // Simple test function with minimal data
  static Future<bool> simpleTestEmail() async {
    try {
      print('=== SIMPLE TEST EMAIL DEBUG ===');
      print('Sending simple test email to: $_adminEmail');
      
      final response = await http.post(
        Uri.parse(_emailjsUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'service_id': _emailjsServiceId,
          'template_id': _emailjsTemplateId,
          'user_id': _emailjsUserId,
          'template_params': {
            'to_email': _adminEmail,
            'email': _adminEmail, // Alternative parameter name
            'to_name': 'Admin',
            'name': 'Admin', // Alternative parameter name
            'subject': 'Simple Test',
            'message': 'This is a simple test email.',
            'content': 'This is a simple test email.', // Alternative parameter name
            'from_name': 'Test',
            'reply_to': _adminEmail,
          },
        }),
      );

      print('Simple test response status: ${response.statusCode}');
      print('Simple test response body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Simple test email sent successfully!');
        return true;
      } else {
        print('❌ Simple test email failed. Status: ${response.statusCode}, Body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Simple test email error: $e');
      return false;
    }
  }

  // Test function to verify email configuration
  static Future<bool> testEmailConfiguration() async {
    print('Testing email configuration...');
    return await sendEmail(
      to: _adminEmail,
      subject: 'Email Test - IoT Security System',
      text: '''
This is a test email to verify that the email service is working correctly.

If you receive this email, the email configuration is working properly.

Test Time: ${DateTime.now().toString()}

Best regards,
IoT Security System
      ''',
    );
  }

  // Validate EmailJS service
  static Future<Map<String, dynamic>> validateEmailService() async {
    try {
      print('Validating EmailJS service...');
      
      // Test with a simple request
      final response = await http.post(
        Uri.parse(_emailjsUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'service_id': _emailjsServiceId,
          'template_id': _emailjsTemplateId,
          'user_id': _emailjsUserId,
          'template_params': {
            'to_email': _adminEmail,
            'email': _adminEmail, // Alternative parameter name
            'to_name': 'Admin',
            'name': 'Admin', // Alternative parameter name
            'subject': 'Validation Test',
            'message': 'This is a validation test message.',
            'content': 'This is a validation test message.', // Alternative parameter name
            'from_name': 'Validation',
            'reply_to': _adminEmail,
          },
        }),
      );
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'EmailJS service is available',
          'details': response.body
        };
      } else {
        return {
          'success': false,
          'message': 'EmailJS service is not available',
          'error': 'Status: ${response.statusCode}, Body: ${response.body}'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'EmailJS service validation failed',
        'error': e.toString()
      };
    }
  }

  // Send notification to admin about new user registration
  static Future<bool> sendNewUserNotificationToAdmin({
    required String userEmail,
    required String userName,
  }) async {
    print('Sending new user notification to admin for: $userEmail');
    return await sendEmail(
      to: _adminEmail,
      subject: 'New User Registration - Requires Approval',
      text: '''
Hello Admin,

A new user has registered for the IoT Security System and requires your approval.

User Details:
- Email: $userEmail
- Name: $userName
- Registration Time: ${DateTime.now().toString()}

Please log in to the admin panel to approve or reject this registration.

Best regards,
IoT Security System
      ''',
    );
  }

  // Send registration pending email
  static Future<bool> sendRegistrationPendingEmail(String userEmail) async {
    print('Sending registration pending email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Registration Received - Pending Approval',
      text: '''
Hello!

Thank you for registering with our IoT Security System. Your registration has been received and is currently pending admin approval.

You will receive another email once your account has been approved.

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account approved email
  static Future<bool> sendAccountApprovedEmail(String userEmail) async {
    print('Sending account approved email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Account Approved - Welcome!',
      text: '''
Hello!

Great news! Your account has been approved by the administrator. You can now log in to the IoT Security System.

Welcome aboard!

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account rejected email
  static Future<bool> sendAccountRejectedEmail(String userEmail) async {
    print('Sending account rejected email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Registration Status Update',
      text: '''
Hello!

We regret to inform you that your registration for the IoT Security System has not been approved at this time.

If you believe this is an error, please contact the system administrator.

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account deleted email
  static Future<bool> sendAccountDeletedEmail(String userEmail) async {
    print('Sending account deleted email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Account Deleted',
      text: '''
Hello!

Your account has been deleted from the IoT Security System by the administrator.

If you have any questions, please contact the system administrator.

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account blocked email
  static Future<bool> sendAccountBlockedEmail(String userEmail) async {
    print('Sending account blocked email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Account Blocked - Access Suspended',
      text: '''
Hello!

Your account has been blocked by the administrator and your access to the IoT Security System has been suspended.

If you believe this is an error or have any questions, please contact the system administrator.

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account unblocked email
  static Future<bool> sendAccountUnblockedEmail(String userEmail) async {
    print('Sending account unblocked email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Account Unblocked - Access Restored',
      text: '''
Hello!

Great news! Your account has been unblocked by the administrator and your access to the IoT Security System has been restored.

You can now log in to the system normally.

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account promoted email
  static Future<bool> sendAccountPromotedEmail(String userEmail) async {
    print('Sending account promoted email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Account Promoted - Admin Access Granted',
      text: '''
Hello!

Congratulations! Your account has been promoted to administrator by the system administrator.

You now have admin privileges and can access the admin panel to manage users and system settings.

Best regards,
IoT Security System Team
      ''',
    );
  }

  // Send account demoted email
  static Future<bool> sendAccountDemotedEmail(String userEmail) async {
    print('Sending account demoted email to: $userEmail');
    return await sendEmail(
      to: userEmail,
      subject: 'Account Demoted - Admin Access Removed',
      text: '''
Hello!

Your account has been demoted from administrator to regular user by the system administrator.

You no longer have admin privileges and will access the regular user dashboard.

Best regards,
IoT Security System Team
      ''',
    );
  }
} 