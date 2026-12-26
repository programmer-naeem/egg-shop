// Walks through the app in a real browser, the way the shop owner would,
// and saves a picture of each screen.
//
//   node walk_through.js <build/web> <output folder> [light|dark]
const { chromium } = require('playwright');
const fs = require('fs');
const http = require('http');
const path = require('path');

const [, , webRoot = 'build/web', output = 'walk-through', theme = 'light'] =
  process.argv;

const types = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
};

const server = http.createServer((request, response) => {
  const name = decodeURIComponent(request.url.split('?')[0]);
  const file = path.join(webRoot, name === '/' ? 'index.html' : name);
  fs.readFile(file, (error, content) => {
    if (error) return response.writeHead(404).end();
    const type = types[path.extname(file)] ?? 'application/octet-stream';
    response.writeHead(200, { 'Content-Type': type }).end(content);
  });
});

async function main() {
  fs.mkdirSync(output, { recursive: true });
  await new Promise((done) => server.listen(0, '127.0.0.1', done));
  const browser = await chromium.launch();
  const context = await browser.newContext({
    viewport: { width: 360, height: 740 },
    deviceScaleFactor: 2,
    colorScheme: theme,
    acceptDownloads: true,
  });
  const messages = [];
  await context.route('https://wa.me/**', (route) => {
    const text = new URL(route.request().url()).searchParams.get('text');
    if (text) messages.push(text);
    route.fulfill({ body: '' });
  });
  const page = await context.newPage();
  page.setDefaultTimeout(10000);
  const errors = [];
  page.on('pageerror', (error) => errors.push(error.message));

  const settle = () => page.waitForTimeout(700);
  let count = 0;
  const picture = async (name) => {
    await settle();
    const number = String(++count).padStart(2, '0');
    await page.screenshot({ path: path.join(output, `${number}-${name}.png`) });
  };
  // Flutter draws on a canvas. Its accessibility tree is what can be read.
  const openApp = async () => {
    await page.waitForSelector('flt-semantics-placeholder', {
      state: 'attached',
      timeout: 30000,
    });
    await page.waitForTimeout(2000);
    await page.evaluate(() =>
      document.querySelector('flt-semantics-placeholder').click(),
    );
    await settle();
  };
  const tap = async (name) => {
    await page.getByRole('button', { name }).last().click();
    await settle();
  };
  const tabOf = (page, name) =>
    page.getByRole('button', { name: new RegExp(`^${name}`) }).last();
  const openTab = async (name) => {
    await tabOf(page, name).click();
    await settle();
  };
  const write = async (label, text) => {
    await page
      .getByRole('textbox', { name: label })
      .last()
      .click();
    // The field takes a moment to get the keyboard.
    await page.waitForTimeout(250);
    await page.keyboard.press('Control+A');
    await page.keyboard.type(text, { delay: 15 });
  };
  const addParty = async (kind, name, phone, due) => {
    await openTab(kind);
    await tap(`নতুন ${kind}`);
    await write(`${kind}ের নাম`, name);
    await write('হোয়াটসঅ্যাপ নম্বর', phone);
    await write('আগের বাকি', due);
    await picture(`new-${kind === 'দোকান' ? 'dukan' : 'farm'}`);
    await tap('সেভ করুন');
  };

  await page.goto(`http://127.0.0.1:${server.address().port}/`);
  await openApp();
  await picture('home-empty');

  await addParty('দোকান', 'রহিম স্টোর', '01712345678', '2000');
  await tap('ডিম বিক্রি');
  await write('কয়টি ডিম', '500');
  await write('একটির দাম', '11.5');
  await write('কত টাকা পেলেন', '3000');
  await picture('sell');
  await tap('সেভ করুন');
  await picture('statement');
  await tap('হোয়াটসঅ্যাপে পাঠান');
  await page.bringToFront();
  await tap('ঠিক আছে');
  await picture('account');
  await tap('ফিরে যান');

  await addParty('খামার', 'করিম পোল্ট্রি', '01912345678', '15000');
  await tap('ডিম কেনা');
  await tap('হাঁসের ডিম');
  await write('কয়টি ডিম', '1200');
  await write('একটির দাম', '14');
  await tap('সেভ করুন');
  await tap('ঠিক আছে');
  await tap('টাকা দিন');
  await write('কত টাকা দিলেন', '5000');
  await picture('pay-farm');
  await tap('সেভ করুন');
  await tap('ঠিক আছে');
  await tap('ফিরে যান');

  await openTab('দোকান');
  await picture('dukans');
  await openTab('হোম');
  await picture('home');

  await openTab('সেটিংস');
  const backup = path.join(output, 'backup.json');
  const [download] = await Promise.all([
    page.waitForEvent('download'),
    tap('ফোনে রাখুন'),
  ]);
  await download.saveAs(backup);
  await picture('settings');

  await page.reload();
  await openApp();
  await openTab('দোকান');
  await page.getByText('৳৪,৭৫০').first().waitFor({ state: 'attached' });

  // Another browser is a new phone: empty, until the file comes in.
  const otherContext = await browser.newContext({
    viewport: { width: 360, height: 740 },
  });
  const other = await otherContext.newPage();
  await other.goto(page.url().split('#')[0]);
  await other.waitForSelector('flt-semantics-placeholder', {
    state: 'attached',
    timeout: 30000,
  });
  await other.waitForTimeout(2000);
  await other.evaluate(() =>
    document.querySelector('flt-semantics-placeholder').click(),
  );
  await other.waitForTimeout(700);
  await tabOf(other, 'সেটিংস').click();
  await other.waitForTimeout(700);
  const [chooser] = await Promise.all([
    other.waitForEvent('filechooser'),
    other.getByRole('button', { name: 'ফাইল থেকে হিসাব আনুন' }).click(),
  ]);
  await chooser.setFiles(backup);
  await other.waitForTimeout(1000);
  await tabOf(other, 'দোকান').click();
  await other.getByText('৳৪,৭৫০').first().waitFor({ state: 'attached' });

  console.log(`WhatsApp message:\n${messages[0]}\n`);
  console.log(`${count} pictures in ${output}`);
  await browser.close();
  if (errors.length > 0) throw new Error(errors.join('\n'));
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
