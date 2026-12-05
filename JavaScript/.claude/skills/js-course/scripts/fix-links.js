// Чинит ссылки во всех .md курса, чтобы они открывались в Zed:
//   [[Имя]], [[Имя|подпись]], [[Имя#раздел|подпись]]  →  [подпись](<относительный/путь/Имя.md>)
//   [текст](<путь>), который никуда не ведёт (файл переехал, например в архив)  →  путь пересчитывается по имени файла.
// Код (```-блоки и `вставки`) не трогает. Ссылку, для которой файл не найден, оставляет как есть и печатает.
// Запуск: node fix-links.js "<папка курса>"
const fs = require('fs');
const path = require('path');

const root = path.resolve(process.argv[2] || '.');
const files = [];
(function walk(dir) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    if (e.name.startsWith('.')) continue;
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p);
    else if (/\.(md|js|html)$/i.test(e.name)) files.push(p);
  }
})(root);

// имя без расширения → путь; .md важнее одноимённых .js
const byName = new Map();
for (const f of files) {
  const ext = path.extname(f);
  const key = path.basename(f, ext).toLowerCase();
  const prev = byName.get(key);
  if (!prev || (ext === '.md' && path.extname(prev) !== '.md')) byName.set(key, f);
  const keyExt = path.basename(f).toLowerCase();
  if (!byName.has(keyExt)) byName.set(keyExt, f);
}
// Старые имена из Obsidian → новые файлы, и подпись по умолчанию
const aliases = {
  'шпаргалки': ['!Справочник', '🗂 Справочник'],
  'справочник': ['!Справочник', '🗂 Справочник'],
  'план курса': ['План курса', '📋 План курса'],
  'главная': ['!Главная', '🏠 Главная'],
  'main': ['!Главная', '🏠 Главная'],
  'календарь': ['Календарь', '📆 Календарь'],
  'календарь.js': ['Календарь', '📆 Календарь'],
  'правила': ['Правила', '📏 Правила'],
};
const stripEmoji = (s) => s.replace(/^[^\p{L}\p{N}]+/u, '').trim();

function resolve(name) {
  let n = name.trim();
  let a = aliases[stripEmoji(n).toLowerCase()];
  if (a) n = a[0];
  const f = byName.get(n.toLowerCase()) || byName.get(stripEmoji(n).toLowerCase());
  return f ? { file: f, label: a ? a[1] : null } : null;
}
// Путь, начинающийся с «!» (как «!Главная.md»), получает «./»: «<!…» превью может принять за HTML
const rel = (from, to) => {
  const r = path.relative(path.dirname(from), to).split(path.sep).join('/');
  return r.startsWith('!') ? './' + r : r;
};

let changedFiles = 0, converted = 0, repaired = 0;
const missing = [];

function fixText(text, file) {
  // [[цель|подпись]]; в таблицах «|» экранирован как «\|»
  text = text.replace(/\[\[([^\[\]\n]+?)\]\]/g, (m, inner) => {
    const parts = inner.split(/\\?\|/);
    const target = parts[0].replace(/#.*$/, '').trim();
    const r = resolve(target);
    if (!r) { missing.push(`${path.relative(root, file)}: ${m}`); return m; }
    const label = (parts[1] && parts[1].trim()) || r.label || target;
    converted++;
    return `[${label}](<${rel(file, r.file)}>)`;
  });
  // [текст](<путь>) — пересчитать путь, если файл не найден
  text = text.replace(/\]\(<([^>\n]+)>\)/g, (m, p) => {
    if (/^[a-z]+:/i.test(p)) return m;
    const [target, anchor] = p.split('#');
    if (!p.startsWith('!') && fs.existsSync(path.resolve(path.dirname(file), target))) return m;
    const base = path.basename(target);
    const r = resolve(base.replace(/\.md$/i, '')) || resolve(base);
    if (!r) { missing.push(`${path.relative(root, file)}: ${p}`); return m; }
    repaired++;
    return `](<${rel(file, r.file)}${anchor ? '#' + anchor : ''}>)`;
  });
  return text;
}

for (const file of files.filter((f) => f.endsWith('.md'))) {
  const src = fs.readFileSync(file, 'utf8');
  const out = [];
  let inFence = false;
  for (const line of src.split('\n')) {
    if (/^\s*(```|~~~)/.test(line)) { inFence = !inFence; out.push(line); continue; }
    if (inFence) { out.push(line); continue; }
    // нечётные куски между ` — inline-код, их не трогаем
    out.push(line.split('`').map((s, i) => (i % 2 ? s : fixText(s, file))).join('`'));
  }
  const res = out.join('\n');
  if (res !== src) { fs.writeFileSync(file, res); changedFiles++; }
}

console.log(`Ссылки: преобразовано [[…]] — ${converted}, исправлено путей — ${repaired}, файлов изменено — ${changedFiles}`);
for (const m of missing) console.log(`⚠️ Не найден файл для ссылки — ${m}`);
