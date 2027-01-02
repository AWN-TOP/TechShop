const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { defineSecret } = require('firebase-functions/params');
const { logger } = require('firebase-functions');
const {
  onDocumentCreated,
  onDocumentUpdated,
} = require('firebase-functions/v2/firestore');
const {
  buildOrderReceipt,
  receiptFilename,
} = require('./order_receipt');

initializeApp();
const db = getFirestore();

exports.sendAnnouncement = onDocumentCreated('announcements/{id}', async (event) => {
  const data = event.data?.data();
  if (!data) return;
  const type = ['discount', 'store', 'system', 'location'].includes(data.type)
    ? data.type
    : 'system';
  await getMessaging().send({
    topic: type,
    notification: { title: data.title || 'AWN', body: data.body || '' },
    data: {
      type,
      notificationKey: `announcement:${event.params.id}`,
    },
    android: {
      priority: 'HIGH',
      notification: { channelId: 'awn_notifications', sound: 'default' },
    },
  });
});

exports.deliverNotification = onDocumentCreated(
  'users/{uid}/notifications/{notificationId}',
  async (event) => {
    const data = event.data?.data();
    if (!data) return;
    const uid = event.params.uid;
    const notificationId = event.params.notificationId;
    const [userSnap, tokenDocs] = await Promise.all([
      db.collection('users').doc(uid).get(),
      db.collection('users').doc(uid).collection('fcmTokens').get(),
    ]);
    const preferences = userSnap.data()?.notificationPreferences;
    const type = data.type || 'order';
    if (preferences?.enabled === false || preferences?.[type] === false) return;
    const tokens = tokenDocs.docs.map((doc) => doc.id).filter(Boolean);
    if (tokens.length === 0) return;

    await getMessaging().sendEachForMulticast({
      tokens,
      notification: { title: data.title || 'AWN', body: data.body || '' },
      data: {
        type,
        orderId: data.orderId || '',
        notificationKey: `personal:${notificationId}`,
      },
      android: {
        priority: 'HIGH',
        notification: { channelId: 'awn_notifications', sound: 'default' },
      },
    });
  },
);


// ---------------------------------------------------------------------------
// Order payment / status notifications (email with PDF receipt + SMS)
// ---------------------------------------------------------------------------

const resendApiKey = defineSecret('RESEND_API_KEY');

const orderNotificationSecrets = [resendApiKey];

function asDate(value) {
  if (value && typeof value.toDate === 'function') return value.toDate();
  if (value instanceof Date) return value;
  if (typeof value === 'string' || typeof value === 'number') return new Date(value);
  return new Date();
}

function shortOrderId(id) {
  return String(id || '').slice(0, 8).toUpperCase();
}

function normalizeMoroccanPhone(raw) {
  let phone = String(raw || '').replace(/[^\d+]/g, '');
  if (!phone) return '';
  if (phone.startsWith('00')) phone = `+${phone.slice(2)}`;
  if (!phone.startsWith('+')) {
    if (phone.startsWith('0')) phone = `+212${phone.slice(1)}`;
    else if (phone.startsWith('212')) phone = `+${phone}`;
    else phone = `+${phone}`;
  }
  return phone;
}

function escapeHtml(value) {
  return String(value ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

function formatMad(value) {
  return `${(Number(value) || 0).toFixed(2)} MAD`;
}

async function resolveOrderContact(order) {
  let email = order.email || '';
  let phone = order.phone || '';
  if ((!email || !phone) && order.userId) {
    try {
      const userSnap = await db.collection('users').doc(order.userId).get();
      const userData = userSnap.data() || {};
      email = email || userData.email || '';
      phone = phone || userData.phone || '';
    } catch (error) {
      logger.warn('Unable to load user contact', error);
    }
  }
  if (!email && order.userId) {
    try {
      const authUser = await getAuth().getUser(order.userId);
      email = authUser.email || '';
    } catch (error) {
      logger.warn('Unable to load Auth email', error);
    }
  }
  return { email, phone: normalizeMoroccanPhone(phone) };
}

function orderSummaryRows(order) {
  const items = Array.isArray(order.items) ? order.items : [];
  const rows = items
    .map(
      (item) =>
        `<tr><td style="padding:6px 0;color:#344054">${escapeHtml(item.quantity)} × ${escapeHtml(item.name)}</td><td style="padding:6px 0;text-align:right;color:#344054">${escapeHtml(formatMad((Number(item.price) || 0) * (Number(item.quantity) || 0)))}</td></tr>`,
    )
    .join('');
  return `${rows}
    <tr><td style="padding-top:12px;border-top:1px solid #e4e7ec;color:#667085">Total</td><td style="padding-top:12px;border-top:1px solid #e4e7ec;text-align:right;font-weight:700;color:#172033">${escapeHtml(formatMad(order.total))}</td></tr>`;
}

function buildOrderEmailHtml({ order, eyebrow, heading, message, paymentText }) {
  const shortId = shortOrderId(order.id);
  return `<!doctype html>
<html><body style="margin:0;padding:24px;background:#f5f4fb;font-family:Arial,sans-serif;color:#172033">
  <div style="max-width:560px;margin:0 auto;background:#ffffff;border:1px solid #e4e7ec;border-radius:16px;overflow:hidden">
    <div style="background:#6c5ce7;padding:24px 28px;color:#ffffff">
      <div style="font-size:13px;letter-spacing:.08em;opacity:.85">${escapeHtml(eyebrow)}</div>
      <h1 style="margin:6px 0 0;font-size:21px">${escapeHtml(heading)}</h1>
    </div>
    <div style="padding:24px 28px">
      <p style="margin:0 0 16px;line-height:1.5;font-size:14px">${escapeHtml(message)}</p>
      <div style="background:#f6f4ff;border-radius:10px;padding:14px 16px;font-size:13px;line-height:1.6">
        <div><strong>Commande</strong> #${escapeHtml(shortId)}</div>
        <div><strong>Statut</strong> : ${escapeHtml(order.status || '')}</div>
        <div><strong>Paiement</strong> : ${escapeHtml(paymentText)}</div>
        <div><strong>Montant</strong> : ${escapeHtml(formatMad(order.total))}</div>
      </div>
      <table style="width:100%;border-collapse:collapse;margin-top:20px;font-size:13px">${orderSummaryRows(order)}</table>
      <p style="margin:20px 0 0;color:#667085;font-size:12px;line-height:1.5">Votre reçu PDF détaillé est joint à cet e-mail.</p>
    </div>
  </div>
</body></html>`;
}

async function sendOrderEmail({ to, subject, html, order }) {
  if (!to) {
    logger.warn('Skipping order email: no recipient', order.id);
    return false;
  }
  const apiKey = resendApiKey.value();
  if (!apiKey) {
    logger.warn('Skipping order email: RESEND_API_KEY is not configured');
    return false;
  }
  const from = process.env.MAIL_FROM || 'AWN <onboarding@resend.dev>';
  const pdf = await buildOrderReceipt(order);
  const response = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      from,
      to: [to],
      subject,
      html,
      attachments: [
        {
          filename: receiptFilename(order),
          content: pdf.toString('base64'),
        },
      ],
    }),
  });
  if (!response.ok) {
    throw new Error(`Resend ${response.status}: ${await response.text()}`);
  }
  return true;
}

async function sendOrderSms({ to, body, order }) {
  if (!to) {
    logger.warn('Skipping order SMS: no recipient', order.id);
    return false;
  }
  const sid = process.env.TWILIO_ACCOUNT_SID;
  const token = process.env.TWILIO_AUTH_TOKEN;
  const from = process.env.TWILIO_FROM_NUMBER;
  if (!sid || !token || !from) {
    logger.warn('Skipping order SMS: Twilio secrets are not configured');
    return false;
  }
  const response = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${sid}/Messages.json`,
    {
      method: 'POST',
      headers: {
        Authorization: `Basic ${Buffer.from(`${sid}:${token}`).toString('base64')}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: new URLSearchParams({ To: to, From: from, Body: body }).toString(),
    },
  );
  if (!response.ok) {
    throw new Error(`Twilio ${response.status}: ${await response.text()}`);
  }
  return true;
}

async function notifyOrder(order, { email, sms, subject, html, paymentText, eyebrow, heading, message }) {
  const contact = await resolveOrderContact(order);
  const results = await Promise.allSettled([
    sendOrderEmail({
      to: contact.email,
      subject,
      html: html(contact),
      order,
    }),
    sendOrderSms({ to: contact.phone, body: sms(contact), order }),
  ]);
  results.forEach((result, index) => {
    if (result.status === 'rejected') {
      logger.error(
        index === 0 ? 'Order email failed' : 'Order SMS failed',
        order.id,
        result.reason,
      );
    }
  });
}

exports.sendOrderConfirmation = onDocumentCreated(
  {
    document: 'orders/{orderId}',
    secrets: orderNotificationSecrets,
  },
  async (event) => {
    const data = event.data?.data();
    if (!data) return;
    const order = { ...data, id: event.params.orderId, createdAt: asDate(data.createdAt) };
    const shortId = shortOrderId(order.id);
    const walletPayment = order.paymentMethod === 'Portefeuille AWN';
    const paymentText = walletPayment
      ? 'Paiement validé via le portefeuille AWN'
      : 'Paiement prévu à la livraison';
    await notifyOrder(order, {
      email: null,
      sms: null,
      subject: walletPayment
        ? `Paiement validé – Commande AWN #${shortId}`
        : `Commande confirmée – AWN #${shortId}`,
      html: () => buildOrderEmailHtml({
        order,
        eyebrow: 'AWN TECH STORE',
        heading: walletPayment
          ? 'Votre paiement est validé'
          : 'Votre commande est confirmée',
        message: walletPayment
          ? `Nous avons bien reçu votre paiement de ${formatMad(order.total)}. Votre commande est enregistrée et vous recevrez une mise à jour à chaque changement de statut.`
          : `Votre commande a bien été enregistrée. Le paiement sera effectué à la livraison. Vous recevrez une mise à jour à chaque changement de statut.`,
        paymentText,
      }),
      sms: () =>
        walletPayment
          ? `AWN: Paiement validé pour votre commande #${shortId}. Merci !`
          : `AWN: Votre commande #${shortId} est confirmée. Paiement à la livraison.`,
      paymentText,
      eyebrow: 'AWN TECH STORE',
      heading: walletPayment
        ? 'Votre paiement est validé'
        : 'Votre commande est confirmée',
      message: '',
    });
  },
);

exports.sendOrderStatusUpdate = onDocumentUpdated(
  {
    document: 'orders/{orderId}',
    secrets: orderNotificationSecrets,
  },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!after || !before || before.status === after.status) return;

    const order = { ...after, id: event.params.orderId, createdAt: asDate(after.createdAt) };
    const shortId = shortOrderId(order.id);
    const status = order.status || '';
    const paymentText = order.paymentMethod === 'Portefeuille AWN'
      ? 'Payé via le portefeuille AWN'
      : 'Paiement à la livraison';
    await notifyOrder(order, {
      email: null,
      sms: null,
      subject: `Mise à jour de votre commande AWN #${shortId} : ${status}`,
      html: () => buildOrderEmailHtml({
        order,
        eyebrow: 'MISE À JOUR DE COMMANDE',
        heading: `Votre commande est maintenant : ${status}`,
        message: 'Le statut de votre commande AWN vient d’être mis à jour. Vous trouverez le reçu actualisé en pièce jointe.',
        paymentText,
      }),
      sms: () => `AWN: Votre commande #${shortId} est maintenant: ${status}.`,
      paymentText,
      eyebrow: 'MISE À JOUR DE COMMANDE',
      heading: `Votre commande est maintenant : ${status}`,
      message: '',
    });
  },
);
