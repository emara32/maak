'use strict';
/* The staff area. It uses the same API as the app: /api/v1/staff/... */

const API = '/api/v1/';
const app = document.getElementById('app');
const dialog = document.getElementById('dialog');
let token = sessionStorage.getItem('maak-staff') || '';
let me = null;
let page = 'home';
let numbers = {};
let timer = 0;
let turn = 0; // Stops an old answer from drawing over a newer page.

const PAGES = [
  ['home', 'الرئيسية', null],
  ['sos', 'بلاغات SOS', ['safety', 'support'], 'open_sos'],
  ['tickets', 'الدعم والبلاغات', ['support', 'safety'], 'open_tickets'],
  ['drivers', 'السائقين', ['reviewer'], 'drivers_waiting'],
  ['documents', 'المستندات', ['reviewer'], 'documents_waiting'],
  ['payouts', 'التحويلات', ['finance'], 'payouts_waiting'],
  ['settings', 'إعدادات النظام', []],
];
const ROLES = { admin: 'مدير', support: 'دعم', safety: 'أمان', reviewer: 'مراجعة', finance: 'مالية' };
const WORDS = {
  open: 'جديد', in_contact: 'جارٍ التواصل', resolved: 'انتهى',
  received: 'جديد', in_review: 'قيد المتابعة', answered: 'تم الرد', closed: 'مغلق',
  draft: 'لم يكتمل', pending: 'في انتظار المراجعة', approved: 'معتمد', rejected: 'مرفوض', on_hold: 'موقوف', expired: 'منتهي',
  requested: 'مطلوب', processing: 'جارٍ التحويل', failed: 'فشل',
};
const PAYOUT = { ...WORDS, received: 'وصل' };
const TONE = { open: 'bad', received: 'wait', in_contact: 'wait', in_review: 'wait', pending: 'wait', requested: 'wait', processing: 'wait', approved: 'ok', resolved: 'ok', answered: 'ok', rejected: 'bad', on_hold: 'bad', failed: 'bad', expired: 'bad' };
const KINDS = { question: 'سؤال', trip_issue: 'مشكلة في رحلة', problem: 'مشكلة', incident: 'حادثة', accident: 'حادث سير', passenger_concern: 'قلق على راكب', passenger_report: 'بلاغ عن راكب', review_report: 'بلاغ عن تقييم' };
const DOCS = { national_id: 'البطاقة الشخصية', driving_license: 'رخصة القيادة', criminal_record: 'صحيفة الحالة الجنائية', profile_photo: 'الصورة الشخصية', vehicle_registration: 'رخصة السيارة', ramp_inspection: 'فحص المنحدر', insurance: 'التأمين' };
const SIDES = { front: 'الأمام', side: 'الجنب', interior: 'الداخل', ramp: 'المنحدر' };
const SETTINGS = {
  service_fee_percent: ['نسبة الخدمة', '%'], search_minutes: ['مدة البحث عن سائق', 'دقيقة'], offer_seconds: ['وقت السائق للرد على الطلب', 'ثانية'], free_waiting_minutes: ['الانتظار المجاني', 'دقيقة'],
  no_show_fee: ['تعويض السائق عند عدم حضور الراكب', 'جنيه'], booked_trip_reminder_minutes: ['بدء الرحلة المحجوزة قبل الموعد بـ', 'دقيقة'], minimum_withdrawal: ['أقل مبلغ للسحب', 'جنيه'],
  payout_weekday: ['يوم التحويل الأسبوعي'], support_phone: ['هاتف الدعم'], support_email: ['بريد الدعم'],
};
const DAYS = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];

/** Builds an element. Text is always added as text, never as HTML, so nothing a person wrote can run here. */
function el(tag, props = {}, ...children) {
  const node = document.createElement(tag);
  for (const [key, value] of Object.entries(props)) {
    if (value === undefined || value === null || value === false) continue;
    if (key.startsWith('on')) node.addEventListener(key.slice(2), value);
    else if (key === 'class') node.className = value;
    else node.setAttribute(key, value === true ? '' : value);
  }
  node.append(...children.flat(3).filter((c) => c !== null && c !== undefined && c !== false));
  return node;
}
const tag = (status, words = WORDS) => el('span', { class: 'tag ' + (TONE[status] || '') + (words === PAYOUT && status === 'received' ? ' ok' : '') }, words[status] || status);
const ltr = (text) => el('span', { class: 'ltr' }, String(text ?? '-'));
const when = (iso) => el('bdi', {}, iso ? new Date(iso).toLocaleString('ar-EG-u-nu-latn', { dateStyle: 'medium', timeStyle: 'short' }) : '-');
const money = (value) => Number(value).toLocaleString('en', { maximumFractionDigits: 2 }) + ' جنيه';
const fact = (name, value) => el('div', {}, el('span', {}, name), value ?? '-');
const phone = (number) => (number ? el('a', { href: 'tel:' + number, class: 'ltr' }, number) : '-');

function toast(text) {
  const box = document.getElementById('toast');
  box.textContent = text;
  box.classList.add('on');
  clearTimeout(box.timer);
  box.timer = setTimeout(() => box.classList.remove('on'), 5000);
}

async function call(path, method = 'GET', body) {
  const answer = await fetch(API + path, {
    method,
    headers: { Accept: 'application/json', 'Accept-Language': 'ar', ...(body ? { 'Content-Type': 'application/json' } : {}), ...(token ? { Authorization: 'Bearer ' + token } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  }).catch(() => { throw new Error('تعذر الاتصال بالسيرفر. تأكد من الإنترنت وحاول مرة أخرى.'); });
  const data = await answer.json().catch(() => ({}));
  if (answer.status === 401 && token && path !== 'auth/logout') {
    leave();
    throw new Error('انتهت الجلسة. سجّل الدخول مرة أخرى.');
  }
  if (!answer.ok) throw new Error(data.message || 'حدث خطأ. حاول مرة أخرى.');
  return data;
}

/** Runs a button action once at a time and shows what went wrong. */
const act = (label, action, kind = '') => el('button', {
  type: 'button', class: kind,
  onclick: async (event) => {
    const button = event.currentTarget;
    button.disabled = true;
    try { await action(); } catch (error) { toast(error.message); } finally { button.disabled = false; }
  },
}, label);

function leave() {
  token = '';
  me = null;
  sessionStorage.removeItem('maak-staff');
  clearInterval(timer);
  if (dialog.open) dialog.close();
  login();
}

/* Dialogs */
function open(title, content, wide = false) {
  dialog.className = wide ? 'wide' : '';
  dialog.replaceChildren(el('h2', {}, title), ...content);
  if (!dialog.open) dialog.showModal();
}
const cancel = () => act('رجوع', async () => dialog.close());

/** Asks for the fields, then runs the action. fields: [name, label, options] */
function ask(title, fields, button, action, danger = false, note = '') {
  const error = el('p', { class: 'error', role: 'alert' });
  const form = el('form', {
    onsubmit: async (event) => {
      event.preventDefault();
      const send = form.querySelector('[type=submit]');
      send.disabled = true;
      error.textContent = '';
      try {
        await action(Object.fromEntries(new FormData(form)));
        dialog.close();
      } catch (problem) { error.textContent = problem.message; } finally { send.disabled = false; }
    },
  }, note && el('p', { class: 'soft' }, note), fields.map(([name, label, more = {}]) => el('label', {}, label, more.long ? el('textarea', { name, required: more.required, maxlength: more.max || 255 }) : el('input', { name, type: more.type || 'text', required: more.required, min: more.min, maxlength: more.max || 255, value: more.value, dir: more.dir }))),
  error, el('div', { class: 'acts' }, el('button', { type: 'submit', class: danger ? 'danger' : 'main' }, button), cancel()));
  open(title, [form]);
  form.querySelector('input, textarea')?.focus();
}

async function showFile(title, url, extra = []) {
  const answer = await fetch(url, { headers: { Authorization: 'Bearer ' + token } });
  if (!answer.ok) throw new Error('الملف غير موجود.');
  const blob = await answer.blob();
  const address = URL.createObjectURL(blob);
  dialog.addEventListener('close', () => URL.revokeObjectURL(address), { once: true });
  const view = blob.type.startsWith('image/') ? el('img', { src: address, alt: title })
    : blob.type === 'application/pdf' ? el('iframe', { src: address, title })
      : el('a', { href: address, download: title }, 'تنزيل الملف');
  open(title, [view, el('div', { class: 'acts' }, extra, cancel())], true);
}

/* Sign in */
function login(message = '') {
  const error = el('p', { class: 'error', role: 'alert' }, message);
  const device = { app: 'staff', platform: 'web', name: 'لوحة الموظفين' };
  let challenge = '';
  const code = el('label', { hidden: true }, 'رمز التحقق', el('input', { name: 'code', autocomplete: 'one-time-code', dir: 'ltr' }));
  const first = [el('label', {}, 'الهاتف أو البريد', el('input', { name: 'login', required: true, autocomplete: 'username', dir: 'ltr' })), el('label', {}, 'كلمة المرور', el('input', { name: 'password', type: 'password', required: true, autocomplete: 'current-password', dir: 'ltr' }))];
  const form = el('form', {
    onsubmit: async (event) => {
      event.preventDefault();
      const input = Object.fromEntries(new FormData(form));
      const send = form.querySelector('[type=submit]');
      send.disabled = true;
      error.textContent = '';
      try {
        const { data } = challenge ? await call('auth/two-factor', 'POST', { challenge, code: input.code, device }) : await call('auth/login', 'POST', { login: input.login, password: input.password, device });
        if (data.two_factor_required) {
          challenge = data.challenge;
          first.forEach((field) => { field.hidden = true; });
          code.hidden = false;
          code.querySelector('input').focus();
          return;
        }
        token = data.token;
        if (!data.user.staff_role) {
          await call('auth/logout', 'POST');
          token = '';
          throw new Error('هذا الحساب ليس من حسابات الموظفين.');
        }
        sessionStorage.setItem('maak-staff', token);
        start(data.user);
      } catch (problem) { error.textContent = problem.message; } finally { send.disabled = false; }
    },
  }, el('img', { src: 'logo.png', alt: '' }), el('h1', {}, 'لوحة معاك'), el('p', { class: 'soft' }, 'لموظفي معاك فقط'), first, code, error, el('button', { type: 'submit', class: 'main' }, 'دخول'));
  app.replaceChildren(el('div', { class: 'login' }, form));
  form.querySelector('input').focus();
}

/* Frame */
const mayOpen = (roles) => roles === null || me.staff_role === 'admin' || roles.includes(me.staff_role);

function start(user) {
  me = user;
  app.replaceChildren(el('div', { class: 'shell' },
    el('nav', { 'aria-label': 'الأقسام' }, el('div', { class: 'brand' }, el('img', { src: 'logo.png', alt: '' }), 'معاك'),
      PAGES.filter(([, , roles]) => mayOpen(roles)).map(([key, name, , count]) => el('button', { type: 'button', id: 'nav-' + key, onclick: () => go(key) }, name, count && el('span', { class: 'count' + (key === 'sos' ? ' red' : ''), 'data-count': count, hidden: true }))),
      el('div', { class: 'end' }, el('span', {}, user.name, el('br'), ROLES[user.staff_role]), act('خروج', async () => { await call('auth/logout', 'POST').catch(() => {}); leave(); }))),
    el('main', { id: 'main', tabindex: '-1' })));
  go(PAGES.some(([key, , roles]) => key === location.hash.slice(1) && mayOpen(roles)) ? location.hash.slice(1) : 'home');
  clearInterval(timer);
  timer = setInterval(refresh, 20000);
}

async function refresh() {
  if (!token) return;
  try {
    const before = numbers.open_sos ?? 0;
    numbers = (await call('staff/summary')).data;
    for (const badge of document.querySelectorAll('[data-count]')) {
      badge.textContent = numbers[badge.dataset.count];
      badge.hidden = !numbers[badge.dataset.count];
    }
    document.title = (numbers.open_sos ? `(${numbers.open_sos}) SOS! ` : '') + 'لوحة معاك';
    if (numbers.open_sos > before) {
      toast('بلاغ SOS جديد');
      if (page === 'sos' && !dialog.open) go('sos');
    }
    if (page === 'home' && document.getElementById('numbers')) drawNumbers();
  } catch { /* The next round tries again. */ }
}

async function go(key, state = {}) {
  page = key;
  history.replaceState(null, '', '#' + key);
  document.querySelectorAll('nav button[id]').forEach((button) => button.toggleAttribute('aria-current', false));
  document.getElementById('nav-' + key)?.setAttribute('aria-current', 'page');
  const mine = ++turn;
  const main = document.getElementById('main');
  main.setAttribute('aria-busy', 'true');
  try {
    const content = await VIEWS[key](state);
    if (mine === turn) main.replaceChildren(...content.flat(3).filter(Boolean));
  } catch (error) {
    if (mine === turn && me) main.replaceChildren(el('div', { class: 'empty' }, el('p', {}, error.message), act('إعادة المحاولة', () => go(key, state), 'main')));
  }
  main.removeAttribute('aria-busy');
}

const head = (title, ...more) => el('div', { class: 'top' }, el('h1', {}, title), el('div', { class: 'filters' }, ...more));
const choose = (label, options, value, change) => {
  const box = el('select', { 'aria-label': label, onchange: (event) => change(event.target.value) }, Object.entries(options).map(([key, name]) => el('option', { value: key }, name)));
  box.value = value;
  return box;
};
const list = (rows, empty, draw) => (rows.length ? el('div', { class: 'list' }, rows.map(draw)) : el('div', { class: 'empty' }, empty));
const pager = (meta, key, state) => meta && meta.last_page > 1 && el('div', { class: 'top', style: null }, el('span', { class: 'soft' }, `صفحة ${meta.current_page} من ${meta.last_page}`), el('div', { class: 'acts' }, meta.current_page > 1 && act('السابق', () => go(key, { ...state, page: meta.current_page - 1 })), meta.current_page < meta.last_page && act('التالي', () => go(key, { ...state, page: meta.current_page + 1 }))));
const query = (state) => new URLSearchParams(Object.entries(state).filter(([, value]) => value)).toString();
const pick = (all, ...keys) => ({ '': 'الكل', ...Object.fromEntries(keys.map((key) => [key, all[key]])) });

function drawNumbers() {
  const cards = [['open_sos', 'بلاغات SOS مفتوحة', 'sos', true], ['urgent_tickets', 'بلاغات عاجلة', 'tickets', true], ['open_tickets', 'بلاغات مفتوحة', 'tickets'], ['drivers_waiting', 'سائقين في الانتظار', 'drivers'], ['documents_waiting', 'مستندات للمراجعة', 'documents'], ['payouts_waiting', 'تحويلات مطلوبة', 'payouts'], ['trips_now', 'رحلات جارية'], ['trips_searching', 'رحلات تبحث عن سائق'], ['drivers_online', 'سائقين متصلين']];
  document.getElementById('numbers')?.replaceChildren(...cards.map(([key, name, to, hot]) => {
    const open = to && mayOpen(PAGES.find(([k]) => k === to)[2]);
    return el('button', { type: 'button', class: hot && numbers[key] ? 'hot' : '', disabled: null, onclick: open ? () => go(to) : null, tabindex: open ? null : '-1' }, el('b', {}, String(numbers[key] ?? 0)), name);
  }));
}

/* Pages */
const VIEWS = {
  async home() {
    await refresh();
    queueMicrotask(() => setTimeout(drawNumbers));
    return [head('أهلًا ' + me.name.split(' ')[0]), el('div', { class: 'numbers', id: 'numbers' })];
  },

  async sos(state) {
    const { data, meta } = await call('staff/sos?' + query(state));
    const move = (row, status, title, button) => ask(title, [['note', 'ملاحظة للفريق', { long: true, max: 2000 }]], button, async ({ note }) => { await call(`staff/sos/${row.id}/status`, 'POST', { status, ...(note ? { note } : {}) }); go('sos', state); refresh(); });
    return [head('بلاغات SOS', choose('الحالة', pick(WORDS, 'open', 'in_contact', 'resolved'), state.status || '', (status) => go('sos', { status }))),
      list(data, 'لا توجد بلاغات.', (row) => el('div', { class: 'item' + (row.status === 'open' ? ' hot' : '') },
        el('div', { class: 'row' }, el('div', {}, el('h3', {}, row.user.name, ' ', tag(row.status), row.safe_at && el('span', { class: 'tag ok' }, 'قال إنه بخير')), el('div', { class: 'soft' }, ltr(row.number), ' · ', when(row.created_at))),
          el('div', { class: 'acts' }, row.status === 'open' && act('بدأت التواصل', async () => { await call(`staff/sos/${row.id}/status`, 'POST', { status: 'in_contact' }); go('sos', state); refresh(); }, 'main'), row.status !== 'resolved' && act('إنهاء البلاغ', async () => move(row, 'resolved', 'إنهاء البلاغ', 'تأكيد الإنهاء')))),
        el('div', { class: 'facts' }, fact('الهاتف', phone(row.user.phone)), fact('المكان', row.latitude !== null ? el('a', { href: `https://www.openstreetmap.org/?mlat=${row.latitude}&mlon=${row.longitude}#map=17/${row.latitude}/${row.longitude}`, target: '_blank', rel: 'noopener noreferrer' }, 'افتح على الخريطة') : row.address), fact('الرحلة', row.trip_id ? ltr('#' + row.trip_id) : 'خارج رحلة'), row.staff_note && fact('ملاحظة', row.staff_note)),
        el('div', { class: 'soft' }, row.contacts.length ? ['جهات الاتصال: ', row.contacts.map((c, i) => [i ? '، ' : '', c.name, ' ', phone(c.phone), c.notified_at ? '' : ' (لم تصله رسالة)'])] : 'لا توجد جهات اتصال مسجلة.'))),
      pager(meta, 'sos', state)];
  },

  async tickets(state) {
    const { data, meta } = await call('staff/tickets?' + query(state));
    return [head('الدعم والبلاغات', choose('الحالة', pick(WORDS, 'received', 'in_review', 'answered', 'closed'), state.status || '', (status) => go('tickets', { status }))),
      list(data, 'لا توجد بلاغات بهذه الحالة.', (row) => el('div', { class: 'item' + (row.is_urgent && row.status !== 'closed' ? ' hot' : '') }, el('div', { class: 'row' },
        el('div', {}, el('h3', {}, KINDS[row.kind], ' ', tag(row.status), row.is_urgent && el('span', { class: 'tag bad' }, 'عاجل')), el('div', { class: 'soft' }, el('bdi', {}, row.user.name), ' · ', ltr(row.number), ' · ', when(row.created_at)), row.description && el('div', {}, row.description.slice(0, 140) + (row.description.length > 140 ? '...' : ''))),
        act('فتح', () => openTicket(row, state))))), pager(meta, 'tickets', state)];
  },

  async drivers(state) {
    if (state.id) return driverPage(state.id);
    const search = el('input', { type: 'search', placeholder: 'اسم أو هاتف أو رقم السائق', 'aria-label': 'بحث', onchange: (event) => go('drivers', { ...state, page: '', search: event.target.value.trim() }) });
    search.value = state.search || '';
    const { data, meta } = await call('staff/drivers?' + query(state));
    return [head('السائقين', search, choose('الحالة', pick(WORDS, 'pending', 'approved', 'on_hold', 'rejected', 'draft'), state.status || '', (status) => go('drivers', { search: state.search, status }))),
      list(data, 'لا يوجد سائقين بهذه الحالة.', (row) => el('div', { class: 'item row' }, el('div', {}, el('h3', {}, row.name, ' ', tag(row.status)), el('div', { class: 'soft' }, ltr(row.number), ' · ', ltr(row.phone), row.submitted_at && [' · أرسل الطلب ', when(row.submitted_at)])), act('فتح الملف', () => go('drivers', { id: row.id })))),
      pager(meta, 'drivers', state)];
  },

  async documents(state) {
    const status = state.status || 'pending';
    const { data, meta } = await call('staff/documents?' + query({ ...state, status }));
    return [head('المستندات', choose('الحالة', { pending: WORDS.pending, approved: WORDS.approved, rejected: WORDS.rejected }, status, (value) => go('documents', { status: value }))),
      list(data, 'لا توجد مستندات بهذه الحالة.', (row) => el('div', { class: 'item' }, documentRow(row, () => go('documents', state), row.driver))), pager(meta, 'documents', state)];
  },

  async payouts(state) {
    const { data, meta } = await call('staff/payouts?' + query(state));
    const done = () => { go('payouts', state); refresh(); };
    const set = (row, status, extra = {}) => call(`staff/payouts/${row.id}/status`, 'POST', { status, ...extra }).then(done);
    return [head('التحويلات', choose('الحالة', pick(PAYOUT, 'requested', 'processing', 'received', 'failed'), state.status || '', (status) => go('payouts', { status }))),
      list(data, 'لا توجد تحويلات بهذه الحالة.', (row) => el('div', { class: 'item' }, el('div', { class: 'row' },
        el('div', {}, el('h3', {}, money(row.amount), ' ', tag(row.status, PAYOUT)), el('div', { class: 'soft' }, el('bdi', {}, row.driver.name), ' · ', ltr(row.number), ' · ', when(row.requested_at))),
        el('div', { class: 'acts' }, row.status === 'requested' && act('بدأ التحويل', () => set(row, 'processing'), 'main'),
          ['requested', 'processing'].includes(row.status) && act('وصل', async () => ask('تأكيد وصول التحويل', [['bank_reference', 'رقم العملية في البنك', { required: true, max: 100, dir: 'ltr' }]], 'تأكيد', (input) => set(row, 'received', input))),
          ['requested', 'processing'].includes(row.status) && act('فشل', async () => ask('فشل التحويل', [['reason', 'السبب', { required: true }]], 'رد المبلغ للمحفظة', (input) => set(row, 'failed', input), true, 'المبلغ سيعود إلى محفظة السائق.'), 'danger'))),
      el('div', { class: 'facts' }, fact('الحساب', [row.account.bank || 'محفظة', ' ', ltr('•••• ' + row.account.last_four)]), fact('باسم', row.account.account_name), row.failure_reason && fact('سبب الفشل', row.failure_reason)))), pager(meta, 'payouts', state)];
  },

  async settings() {
    const { data } = await call('staff/settings');
    const save = (key, value) => call('staff/settings/' + key, 'PUT', { value }).then(() => { toast('تم الحفظ'); go('settings'); });
    const row = (item) => {
      const [name, unit] = SETTINGS[item.key];
      const isText = item.key.startsWith('support_');
      const input = item.key === 'payout_weekday' ? choose(name, Object.fromEntries(DAYS.map((day, i) => [i, day])), item.value, () => {}) : el('input', { type: isText ? 'text' : 'number', step: 'any', value: item.value ?? '', dir: 'ltr', 'aria-label': name });
      return el('div', { class: 'item row' }, el('h3', {}, name), el('div', { class: 'filters' }, input, unit && el('span', { class: 'soft' }, unit), act('حفظ', () => save(item.key, isText ? input.value.trim() || null : Number(input.value)))));
    };
    const pause = data.find((item) => item.key === 'maintenance');
    return [head('إعدادات النظام'), el('p', { class: 'soft' }, 'أي تغيير يطبق على الرحلات الجديدة فورًا، ويتسجل باسمك.'), el('div', { class: 'list' }, Object.keys(SETTINGS).map((key) => data.find((item) => item.key === key)).filter(Boolean).map(row),
      pause && el('div', { class: 'item row' }, el('div', {}, el('h3', {}, 'وضع الصيانة ', tag(pause.value?.active ? 'on_hold' : 'approved', { on_hold: 'مفعّل', approved: 'متوقف' })), el('div', { class: 'soft' }, 'يعرض شاشة الصيانة لكل المستخدمين.')), act(pause.value?.active ? 'إيقاف الصيانة' : 'تفعيل الصيانة', async () => ask('تأكيد', [], pause.value?.active ? 'إيقاف الصيانة' : 'تفعيل الصيانة', () => save('maintenance', { active: !pause.value?.active, back_at: null }), !pause.value?.active), pause.value?.active ? 'main' : 'danger')))];
  },
};

function documentRow(row, done, driver) {
  const review = (status, extra = {}) => call(`staff/documents/${row.id}/review`, 'POST', { status, ...extra }).then(() => { if (dialog.open) dialog.close(); done(); refresh(); });
  const buttons = () => row.status === 'pending' ? [act('اعتماد', () => review('approved'), 'main'), act('رفض', async () => ask('رفض المستند', [['reason', 'السبب الذي سيظهر للسائق', { required: true }]], 'رفض', (input) => review('rejected', input), true), 'danger')] : [];
  return el('div', { class: 'row' }, el('div', {}, el('h3', {}, DOCS[row.type], ' ', tag(row.status)), el('div', { class: 'soft' }, driver && [el('bdi', {}, driver.name), ' · '], row.expires_on ? ['ينتهي ', ltr(row.expires_on)] : 'بدون تاريخ انتهاء', row.rejection_reason && [' · السبب: ', row.rejection_reason])),
    el('div', { class: 'acts' }, act('عرض', () => showFile(DOCS[row.type], row.front_url, buttons())), row.back_url && act('الوجه الخلفي', () => showFile(DOCS[row.type], row.back_url, buttons())), buttons()));
}

async function driverPage(id) {
  const { data } = await call('staff/drivers/' + id);
  const { driver, person } = data;
  const again = () => go('drivers', { id });
  const set = (status, extra = {}) => call(`staff/drivers/${id}/status`, 'POST', { status, ...extra }).then(() => { again(); refresh(); });
  const seen = new Set();
  const latest = data.documents.filter((row) => { const key = row.type + row.vehicle_id; return seen.has(key) ? false : seen.add(key); });
  return [
    el('div', { class: 'top' }, el('div', {}, act('رجوع للقائمة', () => go('drivers')), el('h1', {}, person.name, ' ', tag(driver.status))), el('div', { class: 'acts' },
      driver.status !== 'approved' && driver.status !== 'draft' && act('اعتماد السائق', () => set('approved'), 'main'),
      driver.status === 'pending' && act('طلب تعديل', async () => ask('طلب تعديل', [['reason', 'ما المطلوب من السائق؟', { required: true }]], 'إرسال', (input) => set('rejected', input))),
      driver.status === 'approved' && act('إيقاف مؤقت', async () => ask('إيقاف السائق', [['reason', 'السبب الذي سيظهر للسائق', { required: true }]], 'إيقاف', (input) => set('on_hold', input), true), 'danger'))),
    driver.status_reason && el('p', {}, 'السبب: ', driver.status_reason),
    el('div', { class: 'item' }, el('div', { class: 'facts' }, fact('رقم السائق', ltr(driver.number)), fact('الهاتف', phone(person.phone)), fact('البريد', ltr(person.email)), fact('الرقم القومي', ltr(data.national_id)), fact('التقييم', driver.rating ? `${driver.rating} (${driver.rating_count})` : 'لا يوجد'), fact('الرحلات', String(driver.trips_count)), fact('نسبة القبول', driver.acceptance_rate ? driver.acceptance_rate + '%' : '-'), fact('ينتهي التدريب', ltr(driver.training_expires_on)))),
    el('section', {}, el('h2', {}, 'المستندات'), driver.missing_documents.length ? el('p', { class: 'error' }, 'ناقص: ', driver.missing_documents.map((key) => DOCS[key]).join('، ')) : null, el('div', { class: 'list' }, latest.map((row) => el('div', { class: 'item' }, documentRow(row, again))))),
    el('section', {}, el('h2', {}, 'السيارات'), list(data.vehicles, 'لم يضف سيارة بعد.', (car) => vehicleCard(car, again))),
    me.staff_role === 'admin' && el('section', {}, el('h2', {}, 'حسابات التحويل'), list(data.payout_accounts, 'لم يضف حسابًا بعد.', (row) => el('div', { class: 'item row' }, el('div', {}, el('h3', {}, row.bank || 'محفظة', ' ', ltr('•••• ' + row.last_four), ' ', tag(row.status)), el('div', { class: 'soft' }, 'باسم ', row.account_name)), row.status === 'pending' && el('div', { class: 'acts' }, act('اعتماد', () => call(`staff/payout-accounts/${row.id}/review`, 'POST', { status: 'approved' }).then(again), 'main'), act('رفض', () => call(`staff/payout-accounts/${row.id}/review`, 'POST', { status: 'rejected' }).then(again), 'danger'))))),
  ];
}

function vehicleCard(car, done) {
  const boxes = car.features.map((feature) => {
    const input = el('input', { type: 'checkbox', checked: feature.status !== 'rejected' });
    const until = el('input', { type: 'date', value: feature.approved_until?.slice(0, 10), 'aria-label': 'صالح حتى: ' + feature.name });
    return { feature, input, until, row: el('div', { class: 'row field' }, el('label', { class: 'filters' }, input, feature.name, ' ', tag(feature.status), !feature.is_enabled && el('span', { class: 'tag bad' }, 'السائق أوقفها')), el('div', { class: 'filters soft' }, 'صالح حتى', until)) };
  });
  const review = (status) => call(`staff/vehicles/${car.id}/review`, 'POST', { status, features: boxes.map(({ feature, input, until }) => ({ key: feature.key, status: status === 'approved' && input.checked ? 'approved' : 'rejected', ...(until.value && input.checked && status === 'approved' ? { approved_until: until.value } : {}) })) }).then(done);
  const chair = car.wheelchair;
  return el('div', { class: 'item' }, el('div', { class: 'row' }, el('h3', {}, car.make_model, ' ', String(car.model_year), ' · ', ltr(car.plate_number), ' ', tag(car.status)), el('div', { class: 'acts' }, car.photos.map((photo) => act('صورة ' + SIDES[photo.position], () => showFile(SIDES[photo.position], photo.url))))),
    el('div', { class: 'facts' }, fact('اللون', car.color), fact('المقاعد', String(car.passenger_seats)), fact('أماكن الكراسي المتحركة', String(chair.places)), fact('عرض المنحدر', chair.ramp_width_cm ? chair.ramp_width_cm + ' سم' : '-'), fact('أقصى وزن', chair.ramp_max_weight_kg ? chair.ramp_max_weight_kg + ' كجم' : '-'), fact('يقبل', [chair.accepts_manual && 'يدوي', chair.accepts_folding && 'قابل للطي', chair.accepts_electric && 'كهربائي'].filter(Boolean).join('، ') || '-')),
    el('h3', {}, 'التجهيزات المعتمدة'), boxes.map(({ row }) => row), el('div', { class: 'acts field' }, act('اعتماد السيارة والتجهيزات المختارة', () => review('approved'), 'main'), act('رفض السيارة', () => review('rejected'), 'danger')));
}

async function openTicket(row, state) {
  const { data } = await call(`tickets/${row.id}/messages`);
  const again = () => go('tickets', state);
  const set = (input) => call('staff/tickets/' + row.id, 'PATCH', input).then((answer) => { again(); refresh(); return answer.data; });
  const reply = el('textarea', { maxlength: 2000, 'aria-label': 'الرد', placeholder: 'اكتب ردك هنا' });
  const files = (items) => items.map((file) => act('ملف: ' + (file.name || file.id), () => showFile(file.name || 'ملف', file.url)));
  const details = Object.entries(row.details || {}).map(([key, value]) => fact(key.replaceAll('_', ' '), value === true ? 'نعم' : value === false ? 'لا' : String(value)));
  open(`${KINDS[row.kind]} ${row.number}`, [
    el('div', { class: 'facts' }, fact('من', el('bdi', {}, row.user.name)), fact('الهاتف', phone(row.user.phone)), row.about_user && fact('عن', row.about_user.name), row.trip_id && fact('الرحلة', ltr('#' + row.trip_id)), row.location && fact('المكان', row.location), row.occurred_at && fact('وقت الحدوث', when(row.occurred_at)), row.has_injury !== null && fact('إصابات', row.has_injury ? 'نعم' : 'لا'), fact('طريقة الرد المفضلة', { phone: 'الهاتف', email: 'البريد', app: 'التطبيق' }[row.contact_method]), details),
    row.description && el('p', {}, row.description), el('div', { class: 'acts' }, files(row.attachments)),
    el('div', { class: 'chat' }, data.map((message) => el('p', { class: message.is_mine || message.sender === 'الدعم' ? 'mine' : '' }, message.body, files(message.attachments), el('small', {}, message.sender, ' · ', when(message.created_at))))),
    row.status !== 'closed' && el('div', { class: 'field' }, reply),
    el('div', { class: 'acts' }, row.status !== 'closed' && act('إرسال الرد', async () => {
      if (!reply.value.trim()) return reply.focus();
      await call(`tickets/${row.id}/messages`, 'POST', { body: reply.value.trim() });
      again(); refresh();
      return openTicket({ ...row, status: 'answered' }, state);
    }, 'main'), row.status === 'received' && act('متابعة البلاغ', async () => openTicket({ ...row, ...await set({ status: 'in_review', assigned_to: me.id }) }, state)), row.status !== 'closed' && act('إغلاق البلاغ', async () => { await set({ status: 'closed' }); dialog.close(); }),
    row.about_user && ['admin', 'safety'].includes(me.staff_role) && act('إيقاف حساب ' + row.about_user.name, async () => ask('إيقاف الحساب', [['reason', 'السبب', { required: true }]], 'إيقاف الحساب', async (input) => { await call(`staff/users/${row.about_user.id}/status`, 'POST', { status: 'suspended', ...input }); toast('تم إيقاف الحساب'); }, true, 'سيخرج من كل أجهزته ولن يستطيع الدخول.'), 'danger'), cancel()),
  ], true);
}

/* Start */
if (token) call('me').then(({ data }) => (data.staff_role ? start(data) : leave())).catch(() => login());
else login();
