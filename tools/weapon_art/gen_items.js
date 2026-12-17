// Eşya ikonlarını PNG'ye çevirir: node tools/weapon_art/gen_items.js -> assets/ui/icons/items/<id>.png (128x128)
const {chromium} = require('playwright');
const fs = require('fs'), path = require('path');
const ROOT = path.resolve(__dirname, '../..');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({viewport: {width: 200, height: 200}});
  await p.setContent('<html><body style="margin:0;background:transparent"><div id="d"></div></body></html>');
  await p.addScriptTag({content: fs.readFileSync(path.join(__dirname, 'item_icons.js'), 'utf8') + '\nwindow.ITEM_ICONS=ITEM_ICONS;'});
  const names = await p.evaluate(() => Object.keys(ITEM_ICONS));
  const out = path.join(ROOT, 'assets/ui/icons/items');
  fs.mkdirSync(out, {recursive: true});
  for (const n of names) {
    await p.evaluate((n) => { document.getElementById('d').innerHTML = `<svg id="s" width="128" height="128" viewBox="-1 -1 34 34" style="display:block">${ITEM_ICONS[n]}</svg>`; }, n);
    await (await p.$('#s')).screenshot({path: path.join(out, n + '.png'), omitBackground: true});
  }
  console.log(names.length + ' eşya ikonu');
  await b.close();
})();
