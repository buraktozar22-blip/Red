// Detaylı silah çizimleri, viewBox 0 0 240 90. Ortak gradyanlar DEFS içinde.
const O='stroke="#0a0a0c" stroke-width="2.6" stroke-linejoin="round"';
const DEFS=`<svg width="0" height="0" style="position:absolute"><defs>
<linearGradient id="gSteel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7d8590"/><stop offset=".45" stop-color="#4a5059"/><stop offset="1" stop-color="#262a30"/></linearGradient>
<linearGradient id="gDark" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a4f58"/><stop offset=".5" stop-color="#2a2e34"/><stop offset="1" stop-color="#16181c"/></linearGradient>
<linearGradient id="gWood" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c98a4a"/><stop offset=".5" stop-color="#8e5528"/><stop offset="1" stop-color="#5a3214"/></linearGradient>
<linearGradient id="gWoodL" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e0b07a"/><stop offset=".55" stop-color="#b47a40"/><stop offset="1" stop-color="#7a4a20"/></linearGradient>
<linearGradient id="gBlade" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset=".35" stop-color="#d4dbe3"/><stop offset=".75" stop-color="#9aa4b0"/><stop offset="1" stop-color="#6a7480"/></linearGradient>
<linearGradient id="gRed" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff5a44"/><stop offset=".5" stop-color="#c8202a"/><stop offset="1" stop-color="#7a0c12"/></linearGradient>
<linearGradient id="gGold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe08a"/><stop offset=".5" stop-color="#d49a2a"/><stop offset="1" stop-color="#8a5a10"/></linearGradient>
<linearGradient id="gOlive" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8a9a5a"/><stop offset=".5" stop-color="#5a6a32"/><stop offset="1" stop-color="#34401a"/></linearGradient>
<pattern id="pWrap" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="10" height="10" fill="#1c1420"/><rect width="5" height="10" fill="#3a2a44"/></pattern>
<pattern id="pGrip" width="5" height="5" patternUnits="userSpaceOnUse"><rect width="5" height="5" fill="#24272c"/><circle cx="2.5" cy="2.5" r="1" fill="#3c4048"/></pattern>
<radialGradient id="gFire" cx=".3" cy=".5" r=".7"><stop offset="0" stop-color="#fff6c0"/><stop offset=".35" stop-color="#ffc83d"/><stop offset=".7" stop-color="#ff5a1a"/><stop offset="1" stop-color="#c8202a" stop-opacity="0"/></radialGradient>
</defs></svg>`;
const W={
assault_rifle:`
<path d="M8 40 L52 34 L56 52 L14 62 Q6 60 6 52Z" fill="url(#gWood)" ${O}/>
<path d="M12 44 L48 39" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="52" y="30" width="78" height="22" rx="3" fill="url(#gDark)" ${O}/>
<rect x="58" y="34" width="40" height="4" fill="#5c626c"/>
<path d="M60 26 h26 v6 h-26z" fill="url(#gDark)" ${O}/>
<path d="M86 52 L102 52 Q106 68 116 80 L100 88 Q90 72 86 52Z" fill="url(#gDark)" ${O}/>
<path d="M92 56 Q96 70 104 80" stroke="#6c727c" stroke-width="2" fill="none"/>
<path d="M89 62h13M93 72h13" stroke="#0a0a0c" stroke-width="1.5"/>
<path d="M64 52 L74 52 L70 72 L60 70Z" fill="url(#gWood)" ${O}/>
<path d="M74 52 Q80 62 90 58" fill="none" ${O}/>
<rect x="130" y="34" width="44" height="14" rx="2" fill="url(#gWood)" ${O}/>
<path d="M134 38h36" stroke="#e0b07a" stroke-width="1.5" opacity=".6"/>
<rect x="130" y="28" width="62" height="5" fill="url(#gSteel)" ${O}/>
<rect x="174" y="37" width="46" height="7" fill="url(#gSteel)" ${O}/>
<path d="M186 37 v-9 h5 v9" fill="url(#gDark)" ${O}/>
<rect x="218" y="34" width="14" height="12" rx="2" fill="url(#gDark)" ${O}/>
<path d="M221 37v6M225 37v6M229 37v6" stroke="#0a0a0c" stroke-width="1.5"/>`,
pistol:`
<path d="M40 22 H200 Q206 22 206 28 V44 H40Z" fill="url(#gSteel)" ${O}/>
<path d="M46 26 H200" stroke="#c0c8d2" stroke-width="2.5" opacity=".7"/>
<path d="M56 30v12M62 30v12M68 30v12M74 30v12M80 30v12" stroke="#2a2e34" stroke-width="2.5"/>
<rect x="196" y="16" width="6" height="7" fill="url(#gDark)" ${O}/>
<path d="M40 44 H170 V54 H96 Q92 54 92 58Z" fill="url(#gDark)" ${O}/>
<path d="M50 44 L90 44 L80 86 Q78 90 72 90 L44 90 Q38 90 39 84 Z" fill="url(#pGrip)" ${O}/>
<path d="M54 50 L84 50" stroke="#5c626c" stroke-width="2"/>
<path d="M96 54 Q100 74 120 72 Q132 70 132 54" fill="none" ${O}/>
<path d="M108 54 q4 10 2 14" stroke="#0a0a0c" stroke-width="4" fill="none" stroke-linecap="round"/>
<circle cx="182" cy="36" r="2.5" fill="#16181c"/>`,
shotgun:`
<path d="M4 46 L60 38 L64 56 L12 70 Q4 68 4 60Z" fill="url(#gWoodL)" ${O}/>
<path d="M10 52 L56 44" stroke="#fff0d0" stroke-width="2" opacity=".5"/>
<path d="M60 36 H112 V58 H76 Q70 70 60 66 L62 56Z" fill="url(#gDark)" ${O}/>
<path d="M82 58 Q86 70 98 68 Q104 66 104 58" fill="none" ${O}/>
<rect x="64" y="40" width="40" height="3" fill="#5c626c"/>
<rect x="112" y="34" width="122" height="9" rx="2" fill="url(#gSteel)" ${O}/>
<rect x="112" y="44" width="100" height="8" rx="2" fill="url(#gDark)" ${O}/>
<rect x="134" y="40" width="50" height="18" rx="5" fill="url(#gWoodL)" ${O}/>
<path d="M140 44v10M146 44v10M152 44v10M158 44v10M164 44v10M170 44v10M176 44v10" stroke="#5a3214" stroke-width="2"/>
<circle cx="228" cy="32" r="2.5" fill="#ffc83d" stroke="#0a0a0c" stroke-width="1.5"/>`,
katana:`
<rect x="6" y="38" width="62" height="16" rx="6" fill="url(#pWrap)" ${O}/>
<rect x="4" y="38" width="8" height="16" rx="3" fill="url(#gGold)" ${O}/>
<ellipse cx="74" cy="46" rx="7" ry="20" fill="url(#gGold)" ${O}/>
<ellipse cx="74" cy="46" rx="2.5" ry="14" fill="#5a3a08"/>
<rect x="80" y="39" width="10" height="14" fill="url(#gGold)" ${O}/>
<path d="M90 40 Q160 40 236 26 Q226 40 200 46 Q150 54 90 53Z" fill="url(#gBlade)" ${O}/>
<path d="M92 49 Q150 50 206 40 Q220 36 230 30" stroke="#ffffff" stroke-width="1.6" fill="none" opacity=".9"/>
<path d="M96 46 q8 -3 16 0 q8 3 16 0 q8 -3 16 0 q8 3 16 0 q8 -3 16 0 q8 3 16 -1" stroke="#8a96a4" stroke-width="1.4" fill="none"/>`,
machete:`
<path d="M6 44 Q6 36 14 36 H70 V58 H14 Q6 58 6 50Z" fill="url(#gOlive)" ${O}/>
<circle cx="26" cy="47" r="3.5" fill="url(#gSteel)" stroke="#0a0a0c" stroke-width="1.5"/><circle cx="50" cy="47" r="3.5" fill="url(#gSteel)" stroke="#0a0a0c" stroke-width="1.5"/>
<rect x="68" y="32" width="8" height="30" rx="2" fill="url(#gDark)" ${O}/>
<path d="M76 36 H190 Q232 34 236 52 Q234 58 222 58 L76 60Z" fill="url(#gBlade)" ${O}/>
<path d="M78 40 H190 Q222 40 230 50" stroke="#fff" stroke-width="2" fill="none" opacity=".8"/>
<path d="M150 58 q6 8 2 14 q-3 -6 -8 -8z" fill="#a8121a" stroke="#4a0606" stroke-width="1"/>
<path d="M120 52 q20 4 50 1" stroke="#a8121a" stroke-width="5" stroke-linecap="round" opacity=".85"/>`,
spiked_bat:`
<path d="M6 50 Q6 42 14 42 L40 43 L40 53 L14 54 Q6 54 6 50Z" fill="#1c1e22" ${O}/>
<path d="M14 44 l4 9 M22 43 l4 10 M30 43 l4 10" stroke="#3c4048" stroke-width="2"/>
<path d="M40 43 Q120 36 200 30 Q232 28 234 46 Q232 64 200 62 Q120 58 40 53Z" fill="url(#gWoodL)" ${O}/>
<path d="M60 44 Q130 38 206 34" stroke="#fff0d0" stroke-width="2.5" fill="none" opacity=".55"/>
<g stroke="#0a0a0c" stroke-width="1.5" fill="url(#gSteel)">
<path d="M150 34 l-2 -14 l5 0 z"/><path d="M175 31 l2 -15 l4 1 z"/><path d="M200 30 l-1 -14 l5 1z"/><path d="M222 34 l8 -12 l3 3z"/>
<path d="M160 60 l0 14 l5 -1z"/><path d="M190 62 l3 14 l4 -2z"/><path d="M216 60 l6 12 l3 -3z"/></g>
<path d="M120 40 q30 6 60 -6 M130 56 q30 -8 70 4" stroke="#6a6e76" stroke-width="2.5" fill="none" stroke-dasharray="6 3"/>
<path d="M196 50 q8 6 18 2" stroke="#a8121a" stroke-width="6" stroke-linecap="round" opacity=".85"/>`,
axe:`
<path d="M4 46 Q100 44 210 42 L210 54 Q100 56 4 58 Q0 52 4 46Z" fill="url(#gWood)" ${O}/>
<path d="M10 49 Q100 47 204 45" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="14" y="45" width="24" height="14" rx="3" fill="#1c1e22" ${O}/>
<path d="M186 56 L198 88 L210 56Z" fill="url(#gRed)" ${O}/>
<path d="M184 40 L172 16 Q170 0 198 -4 Q226 0 224 16 L212 40Z" fill="url(#gRed)" ${O}/>
<path d="M170 8 Q198 -18 226 8 L224 16 Q198 -4 172 16Z" fill="url(#gBlade)" ${O}/>
<rect x="180" y="38" width="36" height="20" rx="3" fill="url(#gRed)" ${O}/>
<path d="M186 42h22" stroke="#ff9a88" stroke-width="2.5" opacity=".8"/>
<circle cx="198" cy="48" r="3" fill="#16181c"/>`,
flamethrower:`
<rect x="10" y="22" width="40" height="40" rx="18" fill="url(#gRed)" ${O}/>
<rect x="16" y="28" width="10" height="26" rx="5" fill="#ff9a88" opacity=".5"/>
<rect x="24" y="14" width="12" height="10" rx="2" fill="url(#gSteel)" ${O}/>
<path d="M50 40 H140 V56 H50Z" fill="url(#gDark)" ${O}/>
<path d="M70 56 L86 56 L82 80 L68 78Z" fill="url(#pGrip)" ${O}/>
<path d="M110 56 L122 56 L120 74 L108 74Z" fill="url(#pGrip)" ${O}/>
<rect x="140" y="42" width="52" height="11" fill="url(#gSteel)" ${O}/>
<path d="M150 42v11M160 42v11M170 42v11M180 42v11" stroke="#2a2e34" stroke-width="2"/>
<path d="M192 38 h12 v19 h-12z" fill="url(#gDark)" ${O}/>
<path d="M60 40 Q60 30 80 30 H130" fill="none" stroke="#2a2e34" stroke-width="5"/>
<ellipse cx="220" cy="47" rx="20" ry="12" fill="url(#gFire)"/>`,
cleaver:`
<path d="M6 46 Q6 40 12 40 H80 V54 H12 Q6 54 6 48Z" fill="url(#gWood)" ${O}/>
<circle cx="28" cy="47" r="3" fill="url(#gSteel)" stroke="#0a0a0c" stroke-width="1.3"/><circle cx="46" cy="47" r="3" fill="url(#gSteel)" stroke="#0a0a0c" stroke-width="1.3"/><circle cx="64" cy="47" r="3" fill="url(#gSteel)" stroke="#0a0a0c" stroke-width="1.3"/>
<path d="M80 18 H226 Q232 18 232 24 V72 Q232 76 226 76 H80Z" fill="url(#gBlade)" ${O}/>
<path d="M84 22 H226" stroke="#fff" stroke-width="2.5" opacity=".9"/>
<circle cx="208" cy="34" r="7" fill="#16181c" ${O}/>
<path d="M120 76 q10 -14 30 -10 q16 4 34 -6 V76Z" fill="#a8121a" opacity=".85"/>
<path d="M130 76 q2 8 -2 12" stroke="#a8121a" stroke-width="4" stroke-linecap="round"/>`};
