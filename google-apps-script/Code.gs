/**
 * The Virtual Garage quote-mail endpoint.
 * Deploy as a Web App: Execute as Me; Who has access: Anyone.
 * The sender is the Google account that owns/deploys this script.
 */
const TVG_RECIPIENT = 'thevirtualgarage20@gmail.com';
const TVG_SENDER_NAME = 'The Virtual Garage Website';

// Run this function once from the Apps Script editor while signed in to
// tvgawebmailer@gmail.com to display and approve Google's mail permission.
function authorizeGmail() {
  const remaining = MailApp.getRemainingDailyQuota();
  Logger.log('Gmail authorisation complete. Remaining daily recipients: ' + remaining);
}

function doPost(e) {
  try {
    const raw = e && e.parameter && e.parameter.payload;
    if (!raw || raw.length > 25000) return output_('Invalid request');
    const data = JSON.parse(raw);

    // Quietly discard bot submissions caught by the hidden honeypot field.
    if (String(data.honeypot || '').trim()) return output_('OK');

    const name = clean_(data.name, 120);
    const email = clean_(data.email, 180);
    const phone = clean_(data.phone, 60);
    const subject = clean_(data.subject || 'Website enquiry', 140);
    const message = clean_(data.message, 4000);
    const items = Array.isArray(data.items) ? data.items.slice(0, 30) : [];

    if (!name || !email || !/^\S+@\S+\.\S+$/.test(email) || !phone || !message) {
      return output_('Missing or invalid required details');
    }

    // Basic global throttle to discourage repeated automated submissions.
    const lock = LockService.getScriptLock();
    lock.waitLock(10000);
    const props = PropertiesService.getScriptProperties();
    const last = Number(props.getProperty('TVG_LAST_SEND') || 0);
    if (Date.now() - last < 4000) {
      lock.releaseLock();
      return output_('Please wait before submitting again');
    }
    props.setProperty('TVG_LAST_SEND', String(Date.now()));
    lock.releaseLock();

    const lines = [
      'THE VIRTUAL GARAGE — WEBSITE ENQUIRY',
      '',
      'CUSTOMER DETAILS',
      'Name: ' + name,
      'Email: ' + email,
      'Telephone: ' + phone,
      '',
      'SUBJECT', subject,
      '',
      'CUSTOMER MESSAGE', message,
      '',
      'CART / QUOTE ITEMS'
    ];

    if (!items.length) {
      lines.push('No cart items attached.');
    } else {
      items.forEach(function(item, index) {
        lines.push(
          (index + 1) + '. ' + clean_(item.vehicle, 120) + ' — ' + clean_(item.part, 160),
          '   Quantity: ' + clean_(item.quantity, 10),
          '   Colour: ' + clean_(item.colour, 80),
          '   Material: ' + clean_(item.material, 100),
          '   Price / deposit note: ' + clean_(item.price, 120),
          item.details ? '   Booking / item details: ' + clean_(item.details, 1200) : '',
          ''
        );
      });
    }

    lines.push('', 'Sent automatically by The Virtual Garage website.');
    const hasBooking = items.some(function(item) { return /booking/i.test(String(item.part || '')); });
    const mailSubject = (hasBooking ? 'BOOKING ENQUIRY: ' : items.length ? 'QUOTE REQUEST: ' : 'WEBSITE ENQUIRY: ') + subject;
    MailApp.sendEmail({
      to: TVG_RECIPIENT,
      subject: mailSubject,
      body: lines.join('\n'),
      replyTo: email,
      name: TVG_SENDER_NAME
    });
    return output_('OK');
  } catch (err) {
    console.error(err);
    return output_('Unable to process request');
  }
}

function clean_(value, maxLength) {
  return String(value == null ? '' : value)
    .replace(/[<>\u0000-\u001F\u007F]/g, ' ')
    .trim()
    .slice(0, maxLength);
}

function output_(message) {
  return ContentService.createTextOutput(message).setMimeType(ContentService.MimeType.TEXT);
}
