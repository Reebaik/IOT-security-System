const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');
const cors = require('cors')({origin: true});
admin.initializeApp();

// Configure your email transport
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: 'Reebaikrox@gmail.com',
    pass: 'hueb fbwr clnh wayn'
  }
});

// HTTP function to send emails from Flutter app
exports.sendEmail = functions.https.onRequest((req, res) => {
  return cors(req, res, async () => {
    try {
      // Only allow POST requests
      if (req.method !== 'POST') {
        res.status(405).send('Method not allowed');
        return;
      }

      const { to, subject, text } = req.body;

      // Validate required fields
      if (!to || !subject || !text) {
        res.status(400).send('Missing required fields: to, subject, text');
        return;
      }

      console.log(`Sending email to: ${to}`);
      console.log(`Subject: ${subject}`);

      const mailOptions = {
        from: 'Reebaikrox@gmail.com',
        to,
        subject,
        text
      };

      await transporter.sendMail(mailOptions);
      
      console.log('Email sent successfully');
      res.status(200).send({ success: true, message: 'Email sent successfully' });
    } catch (error) {
      console.error('Error sending email:', error);
      res.status(500).send({ success: false, error: error.message });
    }
  });
});

// Health check endpoint
exports.health = functions.https.onRequest((req, res) => {
  return cors(req, res, () => {
    res.status(200).send({ status: 'ok', message: 'Email service is running' });
  });
});

exports.userStatusChange = functions.firestore
  .document('users/{userId}')
  .onWrite(async (change, context) => {
    const before = change.before.exists ? change.before.data() : null;
    const after = change.after.exists ? change.after.data() : null;

    // New registration
    if (!before && after && after.status === 'pending') {
      await sendMail(
        after.email,
        'Registration Received',
        'Thank you for registering. Please wait for admin approval.'
      );
    }

    // Approved
    if (before && after && before.status === 'pending' && after.status === 'approved') {
      await sendMail(
        after.email,
        'Account Approved',
        'Your account has been approved! You can now log in.'
      );
    }

    // Rejected
    if (before && !after && before.status === 'pending') {
      await sendMail(
        before.email,
        'Registration Rejected',
        'Sorry, your registration was rejected by the admin.'
      );
    }

    // Deleted (optional: for any status)
    if (before && !after && before.status !== 'pending') {
      await sendMail(
        before.email,
        'Account Deleted',
        'Your account has been deleted by the admin.'
      );
    }
  });

async function sendMail(to, subject, text) {
  const mailOptions = {
    from: 'Reebaikrox@gmail.com',
    to,
    subject,
    text
  };
  await transporter.sendMail(mailOptions);
}