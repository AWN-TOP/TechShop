const fs = require('fs');
const path = require('path');
const PDFDocument = require('pdfkit');

const LOGO_PATH = path.join(__dirname, 'assets', 'awn_light.png');
const PURPLE = '#6C5CE7';
const INK = '#172033';
const MUTED = '#667085';
const LINE = '#E4E7EC';
const SOFT = '#F6F4FF';

function clean(value) {
  return String(value ?? '').replace(
    /[^\u0000-\u00FF\u20AC\u2013\u2014\u2018\u2019\u201C\u201D\u2026\u2022\u0152\u0153\u0160\u0161\u0178\u017D\u017E\u2122]/g,
    '?',
  );
}

function money(value) {
  const amount = Number(value) || 0;
  return `${amount.toFixed(2)} MAD`;
}

function formatDate(value) {
  const date = value instanceof Date ? value : new Date(value ?? Date.now());
  if (Number.isNaN(date.getTime())) return '-';
  const two = (n) => String(n).padStart(2, '0');
  return `${two(date.getDate())}/${two(date.getMonth() + 1)}/${date.getFullYear()} ${two(date.getHours())}:${two(date.getMinutes())}`;
}

function shortId(id) {
  return clean(id).slice(0, 8).toUpperCase();
}

function buildOrderReceipt(order) {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({
      size: 'A4',
      margin: 40,
      info: {
        Title: `AWN - Reçu ${shortId(order.id)}`,
        Author: 'AWN Tech Store',
      },
    });
    const chunks = [];
    doc.on('data', (chunk) => chunks.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(chunks)));
    doc.on('error', reject);

    const left = 40;
    const right = doc.page.width - 40;
    const width = right - left;
    const orderId = clean(order.id);
    const items = Array.isArray(order.items) ? order.items : [];
    const subtotal = items.reduce(
      (sum, item) => sum + (Number(item.price) || 0) * (Number(item.quantity) || 0),
      0,
    );
    const itemCount = items.reduce(
      (sum, item) => sum + (Number(item.quantity) || 0),
      0,
    );
    const discount = Number(order.discount) || 0;
    const shipping = Number(order.shipping) || 0;
    const grandTotal =
      Number(order.total) || Math.max(0, subtotal - discount + shipping);

    // Header
    try {
      doc.image(LOGO_PATH, left, 40, { width: 82 });
    } catch (_) {}
    doc
      .font('Helvetica-Bold')
      .fontSize(16)
      .fillColor(PURPLE)
      .text('REÇU DE COMMANDE', left, 42, { width, align: 'right' });
    doc
      .font('Helvetica')
      .fontSize(8.5)
      .fillColor(MUTED)
      .text('AWN Tech Store', left, 66, { width, align: 'right' });

    // Order summary box
    const boxTop = 92;
    doc.roundedRect(left, boxTop, width, 68, 8).fill(SOFT);
    doc
      .font('Helvetica-Bold')
      .fontSize(15)
      .fillColor(INK)
      .text(`Commande #${shortId(order.id)}`, left + 12, boxTop + 10);
    doc
      .font('Helvetica-Bold')
      .fontSize(8.5)
      .fillColor(PURPLE)
      .text(clean(order.status || '').toUpperCase(), left, boxTop + 15, {
        width: width - 12,
        align: 'right',
      });
    doc
      .font('Helvetica')
      .fontSize(8.5)
      .fillColor(MUTED)
      .text(`Date de commande: ${formatDate(order.createdAt)}`, left + 12, boxTop + 34);
    doc
      .fontSize(7)
      .text(`Référence complète: ${orderId}`, left + 12, boxTop + 49);

    // Customer and delivery blocks
    const infoTop = 184;
    const gap = 16;
    const colWidth = (width - gap) / 2;
    const delivery = [order.address, order.city]
      .filter((value) => value && String(value).trim().length > 0)
      .map(clean)
      .join(', ');
    drawInfoBlock(doc, left, infoTop, colWidth, 'CLIENT', [
      clean(order.userName) || '-',
      order.phone ? clean(order.phone) : null,
      `ID client: ${clean(order.userId)}`,
    ]);
    drawInfoBlock(doc, left + colWidth + gap, infoTop, colWidth, 'LIVRAISON & PAIEMENT', [
      delivery || null,
      order.paymentMethod ? clean(order.paymentMethod) : null,
      `${itemCount} article(s)`,
    ]);

    // Items table
    const tableTop = infoTop + 108;
    const colProduct = left;
    const colUnit = left + 265;
    const colQty = left + 380;
    const colTotal = left + 432;
    const headerHeight = 24;
    doc.rect(left, tableTop, width, headerHeight).fill(PURPLE);
    doc
      .font('Helvetica-Bold')
      .fontSize(8.5)
      .fillColor('#FFFFFF')
      .text('Produit', colProduct + 8, tableTop + 8, { width: 245 })
      .text('Prix unitaire', colUnit, tableTop + 8, { width: 105 })
      .text('Qté', colQty, tableTop + 8, { width: 30, align: 'right' })
      .text('Total', colTotal, tableTop + 8, { width: right - colTotal - 8, align: 'right' });

    let y = tableTop + headerHeight;
    items.forEach((item, index) => {
      const name = clean(item.name);
      const unitPrice = money(item.price);
      const qty = String(Number(item.quantity) || 0);
      const lineTotal = money(
        (Number(item.price) || 0) * (Number(item.quantity) || 0),
      );

      doc.font('Helvetica').fontSize(8.5);
      const nameHeight = doc.heightOfString(name, { width: 245 });
      const rowHeight = Math.max(24, nameHeight + 10);

      if (y + rowHeight > doc.page.height - 110) {
        doc.addPage();
        y = doc.page.margins.top;
      }

      if (index % 2 === 1) {
        doc.rect(left, y, width, rowHeight).fill('#F9FAFB');
      }
      doc
        .font('Helvetica')
        .fontSize(8.5)
        .fillColor(INK)
        .text(name, colProduct + 8, y + 7, { width: 245 })
        .text(unitPrice, colUnit, y + 7, { width: 105 })
        .text(qty, colQty, y + 7, { width: 30, align: 'right' })
        .text(lineTotal, colTotal, y + 7, {
          width: right - colTotal - 8,
          align: 'right',
        });
      doc
        .moveTo(left, y + rowHeight)
        .lineTo(right, y + rowHeight)
        .lineWidth(0.5)
        .strokeColor(LINE)
        .stroke();
      y += rowHeight;
    });

    // Totals box
    y += 18;
    const totalsWidth = 224;
    const totalsX = right - totalsWidth;
    const totalsHeight = 96;
    doc
      .roundedRect(totalsX, y, totalsWidth, totalsHeight, 6)
      .lineWidth(0.7)
      .strokeColor(LINE)
      .stroke();

    let totalY = y + 12;
    const amountRow = (label, value, highlight = false) => {
      doc
        .font(highlight ? 'Helvetica-Bold' : 'Helvetica')
        .fontSize(highlight ? 10 : 8.5)
        .fillColor(highlight ? PURPLE : INK)
        .text(label, totalsX + 12, totalY, { width: 105 });
      doc
        .font(highlight ? 'Helvetica-Bold' : 'Helvetica')
        .fontSize(highlight ? 10 : 8.5)
        .fillColor(highlight ? PURPLE : INK)
        .text(value, totalsX + 110, totalY, { width: totalsWidth - 122, align: 'right' });
      totalY += highlight ? 18 : 15;
    };
    amountRow('Sous-total', money(subtotal));
    if (discount > 0) {
      amountRow(
        `Remise${order.promoCode ? ` (${clean(order.promoCode)})` : ''}`,
        `-${money(discount)}`,
      );
    }
    amountRow('Livraison', shipping === 0 ? 'Gratuite' : money(shipping));
    amountRow('TOTAL GÉNÉRAL', money(grandTotal), true);

    // Footer
    doc
      .font('Helvetica')
      .fontSize(8)
      .fillColor(MUTED)
      .text('Merci pour votre commande chez AWN.', left, doc.page.height - 70);
    doc
      .fontSize(7.5)
      .text(`Généré le ${formatDate(new Date())}`, left, doc.page.height - 56, {
        width,
        align: 'right',
      });

    doc.end();
  });
}

function drawInfoBlock(doc, x, y, width, title, lines) {
  doc.roundedRect(x, y, width, 84, 6).fill('#FAFAFB');
  doc
    .font('Helvetica-Bold')
    .fontSize(7.5)
    .fillColor(PURPLE)
    .text(title, x + 10, y + 10, { width: width - 20 });
  const visible = lines.filter((line) => line && String(line).trim().length > 0);
  visible.forEach((line, index) => {
    doc
      .font('Helvetica')
      .fontSize(8.5)
      .fillColor(INK)
      .text(clean(line), x + 10, y + 25 + index * 13, { width: width - 20 });
  });
}

function receiptFilename(order) {
  return `AWN_recu_${shortId(order.id)}.pdf`;
}

module.exports = { buildOrderReceipt, receiptFilename, formatDate, money };
