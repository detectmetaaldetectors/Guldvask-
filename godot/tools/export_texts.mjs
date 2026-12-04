// Zet de teksten (i18n.js) en de helpsectie (help.js) van de webversie om naar JSON voor Godot.
// HTML-opmaak wordt BBCode voor RichTextLabel. Draai: node godot/tools/export_texts.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');

const src = fs.readFileSync(path.join(root, 'src/i18n.js'), 'utf8');
const m = src.match(/const S = (\{[\s\S]*?\n\});\n/);
if (!m) throw new Error('S niet gevonden');
const S = Function(`return (${m[1]});`)();

function bb(html) {
  return html
    .replace(/<span class="kbd">(.*?)<\/span>/g, '[code]$1[/code]')
    .replace(/<b>/g, '[b]').replace(/<\/b>/g, '[/b]')
    .replace(/<i[^>]*>/g, '[i]').replace(/<\/i>/g, '[/i]')
    .replace(/<br\s*\/?>/g, '\n');
}
const out = {};
for (const [lang, table] of Object.entries(S)) {
  out[lang] = {};
  for (const [k, v] of Object.entries(table)) out[lang][k] = bb(v);
}
fs.writeFileSync(path.join(root, 'godot/data/i18n.json'), JSON.stringify(out, null, 1));

const help = await import(pathToFileURL(path.join(root, 'src/help.js')).href);
const H = {};
for (const lang of ['nl', 'sv', 'en']) {
  const html = help.helpHtml(lang);
  const title = html.match(/<h2>❓ (.*?)<\/h2>/)[1];
  const intro = html.match(/<p class="muted">(.*?)<\/p>/)[1];
  const close = html.match(/data-close>(.*?)<\/button>/)[1];
  const sections = [];
  for (const d of html.matchAll(/<details[^>]*><summary><span aria-hidden="true">(.*?)<\/span> (.*?)<\/summary><div class="help-body">([\s\S]*?)<\/div><\/details>/g)) {
    let body = d[3]
      .replace(/\s*\n\s*/g, ' ')
      .replace(/<h4>(.*?)<\/h4>/g, '\n[font_size=17][b]$1[/b][/font_size]\n')
      .replace(/<p[^>]*>(.*?)<\/p>/g, '$1\n\n')
      .replace(/<ul>/g, '').replace(/<\/ul>/g, '\n')
      .replace(/<li>(.*?)<\/li>/g, '  •  $1\n');
    body = bb(body).replace(/\n[ \t]+\n/g, '\n\n').replace(/\n{3,}/g, '\n\n').replace(/^\s+|\s+$/g, '').replace(/ +\n/g, '\n').replace(/\n +(?!•)/g, '\n').replace(/\n{3,}/g, '\n\n');
    sections.push({ icon: d[1], title: d[2], body });
  }
  // Godot-versie: geen browser en geen web-app installeren
  const GODOT = {
    nl: [['Je voortgang wordt vanzelf bewaard op dit apparaat, in deze browser. Een ander apparaat of webadres begint met een lege rugzak.', 'Je voortgang wordt vanzelf bewaard op dit apparaat.'], [' Op een iPhone vraagt Safari eerst om toestemming.', '']],
    sv: [['Allt sparas automatiskt på den här enheten, i den här webbläsaren. En annan enhet eller webbadress börjar med en tom ryggsäck.', 'Allt sparas automatiskt på den här enheten.'], [' På iPhone ber Safari först om lov.', '']],
    en: [['Your progress is saved automatically on this device, in this browser. Another device or web address starts with an empty backpack.', 'Your progress is saved automatically on this device.'], [' On an iPhone, Safari asks for permission first.', '']],
  };
  const godotSections = sections.filter((s) => s.icon !== '📲').map((s) => {
    let body = s.body;
    for (const [a, b] of GODOT[lang]) {
      if (body.includes(a)) body = body.replace(a, b);
    }
    return { ...s, body };
  });
  H[lang] = { title, intro, close, sections: godotSections };
}
fs.writeFileSync(path.join(root, 'godot/data/help.json'), JSON.stringify(H, null, 1));
console.log('ok', Object.keys(out), Object.keys(out.nl).length, H.nl.sections.length);
