// Silah çizimlerini PNG'ye çevirir: node tools/weapon_art/gen.js
// Çıktı: assets/weapons/ui/<aile>.png (480x180, arayüz), assets/weapons/hand/<aile>.png (240x90, elde; kalın dış çizgi)
// + src/weapons/weapon_art_data.gd (tutma noktaları). Playwright gerekir.
const {chromium} = require('playwright');
const fs = require('fs'), path = require('path');
const ROOT = path.resolve(__dirname, '../..');
// Elde tutma noktası (viewBox x; y=47 namlu/sap hattı)
const GRIP = {assault_rifle:68,pistol:64,shotgun:70,katana:40,machete:40,spiked_bat:24,bat:24,axe:26,flamethrower:78,cleaver:44,
 knife:60,sword:30,hammer:28,spear:70,scythe:66,whip:30,smg:66,sniper:64,hunting_rifle:66,revolver:52,rocket:89,bow:120,crossbow:44,
 chainsaw:45,dart:70,drill:58,nailgun:54,molotov:122,pitchfork:70,skateboard:120,ritual_dagger:50,pickaxe:29,brass_knuckles:122,
 grenade_launcher:64,slingshot:110,syringe_gun:66,taser:68,acid_sprayer:84,dynamite:125,wrench:60};
(async () => {
  const src = fs.readFileSync(path.join(__dirname, 'art.js'), 'utf8') + '\n' + fs.readFileSync(path.join(__dirname, 'extra.js'), 'utf8');
  const b = await chromium.launch();
  const p = await b.newPage({viewport: {width: 600, height: 300}});
  await p.setContent('<html><body style="margin:0;background:transparent"><div id="d"></div></body></html>');
  await p.addScriptTag({content: src + '\nwindow.W=W;window.DEFS=DEFS;'});
  const names = await p.evaluate(() => Object.keys(W));
  for (const dir of ['ui', 'hand']) fs.mkdirSync(path.join(ROOT, 'assets/weapons', dir), {recursive: true});
  for (const n of names) {
    for (const [dir, w, sw] of [['ui', 480, null], ['hand', 240, '6']]) {
      await p.evaluate(([n, w, sw]) => {
        let s = W[n];
        if (sw) s = s.replaceAll('stroke-width="2.6"', 'stroke-width="' + sw + '"');
        document.getElementById('d').innerHTML = DEFS + `<svg id="s" width="${w}" height="${w * 90 / 240}" viewBox="-4 -10 248 104" style="display:block">${s}</svg>`;
      }, [n, w, sw]);
      await (await p.$('#s')).screenshot({path: path.join(ROOT, 'assets/weapons', dir, n + '.png'), omitBackground: true});
    }
  }
  // Arayüz/özellik ikonları
  const isrc = fs.readFileSync(path.join(__dirname, 'icons.js'), 'utf8');
  await p.addScriptTag({content: isrc + '\nwindow.ICONS=ICONS;'});
  const inames = await p.evaluate(() => Object.keys(ICONS));
  fs.mkdirSync(path.join(ROOT, 'assets/ui/icons'), {recursive: true});
  for (const n of inames) {
    await p.evaluate((n) => { document.getElementById('d').innerHTML = `<svg id="s" width="128" height="128" viewBox="-1 -1 34 34" style="display:block">${ICONS[n]}</svg>`; }, n);
    await (await p.$('#s')).screenshot({path: path.join(ROOT, 'assets/ui/icons', n + '.png'), omitBackground: true});
  }
  console.log(inames.length + ' ikon');
  let gd = '# OTOMATİK ÜRETİLDİ: tools/weapon_art/gen.js — elle düzenleme\nclass_name WeaponArtData\nextends RefCounted\n\n';
  gd += '## Çizimin viewBox\'ı (-4,-10, 248x104); tutma noktası x (y=47)\nconst VIEW := Rect2(-4, -10, 248, 104)\nconst GRIP := {\n';
  for (const n of names) gd += `\t"${n}": ${GRIP[n] ?? 60},\n`;
  gd += '}\n';
  fs.writeFileSync(path.join(ROOT, 'src/weapons/weapon_art_data.gd'), gd);
  console.log(names.length + ' silah');
  await b.close();
})();
