// Ek silah çizimleri (viewBox 0 0 240 90; O = dış çizgi). art.js içinde W'ye eklenir.
Object.assign(W, {
bat:`
<path d="M6 50 Q6 42 14 42 L40 43 L40 53 L14 54 Q6 54 6 50Z" fill="#1c1e22" ${O}/>
<path d="M14 44 l4 9 M22 43 l4 10 M30 43 l4 10" stroke="#3c4048" stroke-width="2"/>
<path d="M40 43 Q120 36 200 30 Q232 28 234 46 Q232 64 200 62 Q120 58 40 53Z" fill="url(#gWoodL)" ${O}/>
<path d="M60 44 Q130 38 206 34" stroke="#fff0d0" stroke-width="2.5" fill="none" opacity=".55"/>
<path d="M150 40 h22" stroke="#7a4a20" stroke-width="1.5" opacity=".6"/>`,
knife:`
<path d="M30 40 H100 V54 H30 Q22 54 22 47 Q22 40 30 40Z" fill="#1c1e22" ${O}/>
<path d="M36 41v12M48 41v12M60 41v12M72 41v12M84 41v12" stroke="#3c4048" stroke-width="2.5"/>
<rect x="98" y="34" width="10" height="26" rx="3" fill="url(#gSteel)" ${O}/>
<path d="M108 38 H186 Q214 40 226 47 Q210 56 186 56 H108Z" fill="url(#gBlade)" ${O}/>
<path d="M112 41 H184 Q208 42 220 47" stroke="#fff" stroke-width="2" fill="none" opacity=".85"/>
<path d="M120 48 h50" stroke="#7a8490" stroke-width="2"/>`,
sword:`
<rect x="8" y="40" width="44" height="14" rx="5" fill="url(#gWood)" ${O}/>
<path d="M14 41v12M22 41v12M30 41v12M38 41v12" stroke="#5a3214" stroke-width="2"/>
<circle cx="8" cy="47" r="8" fill="url(#gGold)" ${O}/>
<rect x="52" y="24" width="12" height="46" rx="3" fill="url(#gGold)" ${O}/>
<path d="M64 39 H210 L236 47 L210 55 H64Z" fill="url(#gBlade)" ${O}/>
<path d="M68 47 H226" stroke="#8a96a4" stroke-width="2"/>
<path d="M68 42 H208" stroke="#fff" stroke-width="2" opacity=".85"/>`,
hammer:`
<path d="M4 45 Q100 43 176 42 L176 54 Q100 55 4 57 Q0 51 4 45Z" fill="url(#gWood)" ${O}/>
<path d="M10 48 Q100 46 170 45" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="14" y="44" width="26" height="14" rx="3" fill="#1c1e22" ${O}/>
<rect x="168" y="14" width="50" height="66" rx="6" fill="url(#gDark)" ${O}/>
<rect x="214" y="18" width="18" height="58" rx="4" fill="url(#gSteel)" ${O}/>
<path d="M174 22h38" stroke="#7d8590" stroke-width="3"/>
<path d="M164 30 l-10 -6 M164 64 l-10 6" stroke="#2a2e34" stroke-width="5" stroke-linecap="round"/>`,
spear:`
<path d="M2 46 Q100 44 180 43 L180 51 Q100 52 2 54 Q-2 50 2 46Z" fill="url(#gWood)" ${O}/>
<path d="M8 48 Q100 46 176 45" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="60" y="42" width="22" height="12" fill="#5a2a20" ${O}/>
<path d="M62 44l18 8M62 52l18-8" stroke="#a8121a" stroke-width="2"/>
<rect x="172" y="39" width="18" height="16" rx="3" fill="url(#gDark)" ${O}/>
<path d="M190 34 Q214 38 238 47 Q214 56 190 60Z" fill="url(#gBlade)" ${O}/>
<path d="M192 47 H232" stroke="#8a96a4" stroke-width="2"/>`,
scythe:`
<path d="M4 58 Q100 52 190 46 L192 54 Q100 60 6 66 Q0 62 4 58Z" fill="url(#gWood)" ${O}/>
<path d="M10 61 Q100 55 186 49" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="60" y="52" width="10" height="20" rx="3" fill="url(#gWood)" ${O}/>
<rect x="184" y="40" width="18" height="18" rx="3" fill="url(#gDark)" ${O}/>
<path d="M196 42 Q200 6 120 4 Q170 14 178 44Z" fill="url(#gBlade)" ${O}/>
<path d="M190 38 Q190 14 140 8" stroke="#fff" stroke-width="2" fill="none" opacity=".85"/>`,
whip:`
<rect x="6" y="40" width="50" height="14" rx="6" fill="url(#gWood)" ${O}/>
<path d="M14 41v12M24 41v12M34 41v12M44 41v12" stroke="#5a3214" stroke-width="2"/>
<circle cx="6" cy="47" r="6" fill="url(#gSteel)" ${O}/>
<path d="M56 47 C90 20 120 76 150 46 S200 20 236 40" stroke="#0a0a0c" stroke-width="10" fill="none" stroke-linecap="round"/>
<path d="M56 47 C90 20 120 76 150 46 S200 20 236 40" stroke="#8e5528" stroke-width="6" fill="none" stroke-linecap="round"/>
<path d="M56 47 C90 20 120 76 150 46 S200 20 236 40" stroke="#c98a4a" stroke-width="2" fill="none" stroke-dasharray="5 5"/>`,
smg:`
<path d="M10 36 H40 V52 H18 Q10 52 10 44Z" fill="url(#gDark)" ${O}/>
<rect x="40" y="28" width="110" height="26" rx="4" fill="url(#gDark)" ${O}/>
<rect x="46" y="32" width="60" height="4" fill="#5c626c"/>
<path d="M58 22 h40 v7 h-40z" fill="url(#gSteel)" ${O}/>
<rect x="100" y="54" width="16" height="34" rx="2" fill="url(#gDark)" ${O}/>
<path d="M104 60h8M104 68h8M104 76h8" stroke="#5c626c" stroke-width="2"/>
<path d="M60 54 L76 54 L72 80 L56 78Z" fill="url(#pGrip)" ${O}/>
<path d="M76 54 Q82 66 94 62" fill="none" ${O}/>
<rect x="150" y="32" width="40" height="18" rx="2" fill="url(#gSteel)" ${O}/>
<path d="M156 36v10M164 36v10M172 36v10M180 36v10" stroke="#2a2e34" stroke-width="2.5"/>
<rect x="190" y="37" width="34" height="8" fill="url(#gDark)" ${O}/>`,
sniper:`
<path d="M2 44 L46 38 L50 58 L10 66 Q2 64 2 56Z" fill="url(#gOlive)" ${O}/>
<path d="M8 48 L42 43" stroke="#b0c080" stroke-width="2" opacity=".6"/>
<rect x="46" y="36" width="60" height="18" rx="3" fill="url(#gDark)" ${O}/>
<path d="M60 54 L74 54 L68 74 L56 72Z" fill="url(#gOlive)" ${O}/>
<path d="M74 54 Q80 64 92 60" fill="none" ${O}/>
<rect x="56" y="16" width="56" height="12" rx="6" fill="url(#gDark)" ${O}/>
<rect x="48" y="14" width="10" height="16" rx="3" fill="url(#gSteel)" ${O}/>
<rect x="110" y="14" width="10" height="16" rx="3" fill="url(#gSteel)" ${O}/>
<path d="M70 28v8M98 28v8" stroke="#0a0a0c" stroke-width="4"/>
<rect x="106" y="40" width="124" height="7" fill="url(#gSteel)" ${O}/>
<rect x="224" y="37" width="14" height="13" rx="2" fill="url(#gDark)" ${O}/>
<path d="M140 47 l-6 30 M140 47 l10 30" stroke="#16181c" stroke-width="3"/>`,
hunting_rifle:`
<path d="M2 44 L60 38 L64 56 L10 68 Q2 66 2 58Z" fill="url(#gWoodL)" ${O}/>
<path d="M8 49 L56 43" stroke="#fff0d0" stroke-width="2" opacity=".5"/>
<rect x="60" y="36" width="46" height="16" rx="3" fill="url(#gSteel)" ${O}/>
<path d="M84 36 l8 -10 h6" stroke="#0a0a0c" stroke-width="3.5" fill="none" stroke-linecap="round"/>
<path d="M70 52 Q74 64 86 62 Q92 60 92 52" fill="none" ${O}/>
<path d="M100 40 H190 Q196 44 190 52 H100Z" fill="url(#gWoodL)" ${O}/>
<rect x="104" y="36" width="130" height="6" fill="url(#gSteel)" ${O}/>
<rect x="68" y="22" width="44" height="9" rx="4" fill="url(#gDark)" ${O}/>
<path d="M80 31v5M100 31v5" stroke="#0a0a0c" stroke-width="3"/>`,
revolver:`
<path d="M44 34 H150 Q158 34 158 40 V46 H44Z" fill="url(#gSteel)" ${O}/>
<rect x="150" y="36" width="70" height="10" rx="2" fill="url(#gSteel)" ${O}/>
<path d="M50 38 H214" stroke="#e0e6ec" stroke-width="2" opacity=".7"/>
<rect x="212" y="28" width="6" height="8" fill="url(#gDark)" ${O}/>
<rect x="74" y="28" width="48" height="26" rx="8" fill="url(#gDark)" ${O}/>
<path d="M82 32v18M92 32v18M102 32v18M112 32v18" stroke="#5c626c" stroke-width="2.5"/>
<path d="M44 46 L76 46 L64 84 Q62 88 56 88 L34 88 Q28 88 30 82 Z" fill="url(#gWood)" ${O}/>
<path d="M40 56 L66 54" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<path d="M78 54 Q82 70 98 68 Q108 66 108 54" fill="none" ${O}/>
<path d="M44 34 l-8 -6" stroke="#0a0a0c" stroke-width="5" stroke-linecap="round"/>`,
rocket:`
<rect x="20" y="30" width="170" height="30" rx="8" fill="url(#gOlive)" ${O}/>
<path d="M26 36 H184" stroke="#b0c080" stroke-width="3" opacity=".6"/>
<rect x="10" y="26" width="16" height="38" rx="3" fill="url(#gDark)" ${O}/>
<path d="M190 30 L214 20 Q236 45 214 70 L190 60Z" fill="url(#gRed)" ${O}/>
<path d="M200 28 Q214 45 200 62" stroke="#ff9a88" stroke-width="2" fill="none"/>
<rect x="82" y="60" width="14" height="24" rx="2" fill="url(#pGrip)" ${O}/>
<rect x="120" y="60" width="14" height="20" rx="2" fill="url(#pGrip)" ${O}/>
<rect x="90" y="14" width="40" height="14" rx="3" fill="url(#gDark)" ${O}/>
<path d="M60 30v30M150 30v30" stroke="#34401a" stroke-width="3"/>`,
bow:`
<path d="M90 4 Q160 45 90 86" stroke="#0a0a0c" stroke-width="12" fill="none" stroke-linecap="round"/>
<path d="M90 4 Q160 45 90 86" stroke="url(#gWood)" stroke-width="7" fill="none" stroke-linecap="round"/>
<rect x="114" y="36" width="12" height="20" rx="3" fill="#2a1c30" ${O}/>
<path d="M90 4 L90 86" stroke="#f2ead8" stroke-width="2"/>
<path d="M90 45 H222" stroke="#0a0a0c" stroke-width="6"/><path d="M90 45 H222" stroke="url(#gWoodL)" stroke-width="3"/>
<path d="M216 38 L236 45 L216 52Z" fill="url(#gBlade)" ${O}/>
<path d="M90 45 l14 -9 h12 l-14 9 l14 9 h-12z" fill="#c8202a" stroke="#0a0a0c" stroke-width="1.5"/>`,
crossbow:`
<path d="M4 42 L120 38 L122 54 L12 60 Q4 58 4 50Z" fill="url(#gWood)" ${O}/>
<path d="M10 46 L116 42" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<path d="M40 54 L54 54 L48 76 L36 74Z" fill="url(#gWood)" ${O}/>
<rect x="118" y="38" width="80" height="12" rx="2" fill="url(#gDark)" ${O}/>
<path d="M190 6 Q174 44 190 84" stroke="#0a0a0c" stroke-width="11" fill="none" stroke-linecap="round"/>
<path d="M190 6 Q174 44 190 84" stroke="url(#gSteel)" stroke-width="6" fill="none" stroke-linecap="round"/>
<path d="M190 6 L120 44 L190 84" stroke="#f2ead8" stroke-width="2" fill="none"/>
<path d="M120 42 H228" stroke="#0a0a0c" stroke-width="5"/><path d="M120 42 H228" stroke="#c9d0d8" stroke-width="2.5"/>
<path d="M226 37 L238 42 L226 47Z" fill="url(#gBlade)" stroke="#0a0a0c" stroke-width="1.5"/>`,
chainsaw:`
<path d="M10 26 H90 Q100 26 100 36 V66 Q100 74 90 74 H18 Q10 74 10 66Z" fill="#e0892b" ${O}/>
<path d="M14 30 H92" stroke="#ffc07a" stroke-width="3" opacity=".8"/>
<rect x="22" y="40" width="46" height="22" rx="4" fill="#1c1e22" ${O}/>
<path d="M28 44v14M36 44v14M44 44v14M52 44v14M60 44v14" stroke="#3c4048" stroke-width="2.5"/>
<path d="M18 26 Q24 6 50 8 Q72 10 76 26" stroke="#0a0a0c" stroke-width="8" fill="none"/>
<path d="M18 26 Q24 6 50 8 Q72 10 76 26" stroke="#2a2e34" stroke-width="4" fill="none"/>
<path d="M100 36 H220 Q236 36 236 50 Q236 64 220 64 H100Z" fill="url(#gSteel)" ${O}/>
<path d="M100 36 H220 Q236 36 236 50 Q236 64 220 64 H100" stroke="#e0e6ec" stroke-width="3" fill="none" stroke-dasharray="5 4"/>
<path d="M110 50 H222" stroke="#2a2e34" stroke-width="3"/>
<path d="M200 64 q6 8 0 14" stroke="#a8121a" stroke-width="4" stroke-linecap="round"/>`,
dart:`
<path d="M40 47 H190" stroke="#0a0a0c" stroke-width="10" stroke-linecap="round"/>
<rect x="80" y="40" width="80" height="14" rx="6" fill="url(#gSteel)" ${O}/>
<path d="M90 42v10M98 42v10M106 42v10M114 42v10M122 42v10M130 42v10" stroke="#2a2e34" stroke-width="2"/>
<path d="M160 44 H200 L236 47 L200 50 H160Z" fill="url(#gBlade)" ${O}/>
<rect x="56" y="43" width="26" height="8" fill="#2a2e34" ${O}/>
<path d="M60 47 L20 20 L8 22 L36 47 L8 72 L20 74Z" fill="url(#gRed)" ${O}/>
<path d="M56 47 L22 26 M56 47 L22 68" stroke="#ff9a88" stroke-width="2"/>`,
drill:`
<path d="M30 28 H130 Q140 28 140 38 V56 Q140 62 132 62 H30 Q20 62 20 50 V40 Q20 28 30 28Z" fill="#e8c12a" ${O}/>
<path d="M26 34 H134" stroke="#fff0a0" stroke-width="3" opacity=".8"/>
<path d="M46 62 L76 62 L70 86 L40 86Z" fill="#1c1e22" ${O}/>
<rect x="36" y="80" width="46" height="10" rx="2" fill="#e8c12a" ${O}/>
<path d="M76 62 Q80 72 92 70" fill="none" ${O}/>
<path d="M30 36 v18 M38 36 v18 M46 36 v18" stroke="#2a2e34" stroke-width="3"/>
<rect x="140" y="34" width="26" height="26" rx="4" fill="url(#gDark)" ${O}/>
<path d="M166 40 L236 47 L166 54Z" fill="url(#gSteel)" ${O}/>
<path d="M172 41 l8 12 M186 42 l8 10 M200 43 l8 8 M214 45 l6 5" stroke="#2a2e34" stroke-width="2.5"/>`,
nailgun:`
<path d="M24 26 H170 Q182 26 182 38 V52 H24Z" fill="#d84a2a" ${O}/>
<path d="M30 32 H172" stroke="#ff9a7a" stroke-width="3" opacity=".8"/>
<rect x="182" y="34" width="44" height="14" rx="3" fill="url(#gSteel)" ${O}/>
<rect x="224" y="30" width="10" height="22" rx="2" fill="url(#gDark)" ${O}/>
<path d="M120 52 H170 L176 62 H120Z" fill="url(#gSteel)" ${O}/>
<path d="M126 56h44" stroke="#2a2e34" stroke-width="2" stroke-dasharray="3 3"/>
<path d="M44 52 L72 52 L64 86 L36 86Z" fill="#1c1e22" ${O}/>
<path d="M72 52 Q76 66 92 64" fill="none" ${O}/>
<circle cx="150" cy="38" r="6" fill="#2a2e34" stroke="#0a0a0c" stroke-width="1.5"/>`,
molotov:`
<path d="M96 30 H136 V20 H148 V30 Q170 32 172 54 V74 Q172 86 160 86 H84 Q72 86 72 74 V54 Q74 32 96 30Z" fill="#3a8a3a" ${O} opacity=".95"/>
<path d="M80 50 Q80 38 96 36" stroke="#b8f0a0" stroke-width="4" fill="none" stroke-linecap="round"/>
<rect x="72" y="56" width="100" height="16" fill="#f2ead8" ${O}/>
<path d="M90 64 h64" stroke="#c8202a" stroke-width="3"/>
<rect x="134" y="14" width="16" height="10" rx="2" fill="#f2ead8" ${O}/>
<path d="M142 14 Q130 -2 146 -8 Q140 4 156 4 Q160 12 142 14Z" fill="url(#gFire)"/>
<path d="M142 12 Q138 2 146 -2 Q146 6 152 6Z" fill="#fff6c0"/>`,
wrench:`
<path d="M30 40 H176 V54 H30 Q22 54 22 47 Q22 40 30 40Z" fill="url(#gSteel)" ${O}/>
<path d="M34 43 H170" stroke="#e0e6ec" stroke-width="2.5" opacity=".8"/>
<rect x="40" y="42" width="60" height="10" rx="4" fill="#c8202a" ${O}/>
<path d="M176 34 Q176 14 200 12 L214 12 L206 30 L224 30 L232 18 Q240 36 228 52 Q214 66 196 60 Q180 56 176 54Z" fill="url(#gSteel)" ${O}/>
<circle cx="200" cy="42" r="6" fill="#2a2e34" stroke="#0a0a0c" stroke-width="1.5"/>
<circle cx="28" cy="47" r="4" fill="#16181c"/>`,
cleaver_x:'',
pitchfork:`
<path d="M2 46 Q90 44 170 43 L170 51 Q90 52 2 54 Q-2 50 2 46Z" fill="url(#gWood)" ${O}/>
<path d="M8 48 Q90 46 166 45" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="164" y="38" width="16" height="18" rx="3" fill="url(#gDark)" ${O}/>
<path d="M180 22 H192 V72 H180Z" fill="url(#gSteel)" ${O}/>
<path d="M190 24 H230 L236 26 L230 28 H190Z M190 45 H230 L238 47 L230 49 H190Z M190 66 H230 L236 68 L230 70 H190Z" fill="url(#gBlade)" ${O}/>`,
skateboard:`
<path d="M14 34 H226 Q238 34 236 26 Q232 40 222 42 H18 Q8 40 4 26 Q2 34 14 34Z" fill="url(#gRed)" ${O}/>
<rect x="14" y="30" width="212" height="8" rx="4" fill="#1c1e22" ${O}/>
<path d="M90 30 l12 -8 l10 8z" fill="#ffc83d" opacity=".9"/>
<path d="M120 31 h30" stroke="#ffc83d" stroke-width="3"/>
<rect x="44" y="42" width="30" height="8" fill="url(#gSteel)" ${O}/><rect x="166" y="42" width="30" height="8" fill="url(#gSteel)" ${O}/>
<circle cx="48" cy="58" r="10" fill="#f2ead8" ${O}/><circle cx="72" cy="58" r="10" fill="#f2ead8" ${O}/>
<circle cx="170" cy="58" r="10" fill="#f2ead8" ${O}/><circle cx="194" cy="58" r="10" fill="#f2ead8" ${O}/>
<path d="M200 20 q8 -4 12 2" stroke="#a8121a" stroke-width="4" stroke-linecap="round"/>`,
ritual_dagger:`
<path d="M20 40 H86 V54 H20 Q12 54 12 47 Q12 40 20 40Z" fill="url(#pWrap)" ${O}/>
<circle cx="12" cy="47" r="9" fill="#6a1a8a" ${O}/>
<circle cx="12" cy="47" r="4" fill="#d06aff"/>
<path d="M86 30 Q96 47 86 64 L98 64 Q104 47 98 30Z" fill="url(#gGold)" ${O}/>
<path d="M98 39 Q130 30 160 40 Q190 30 236 47 Q190 64 160 54 Q130 64 98 55Z" fill="url(#gBlade)" ${O}/>
<path d="M104 47 H226" stroke="#8a96a4" stroke-width="2"/>
<path d="M130 44 l6 6 m-6 0 l6 -6 M170 44 l6 6 m-6 0 l6 -6" stroke="#b061ff" stroke-width="2"/>`,
pickaxe:`
<path d="M4 46 Q100 44 180 43 L180 53 Q100 55 4 57 Q0 51 4 46Z" fill="url(#gWood)" ${O}/>
<path d="M10 48 Q100 46 176 45" stroke="#e0b07a" stroke-width="2" opacity=".6"/>
<rect x="16" y="44" width="26" height="14" rx="3" fill="#1c1e22" ${O}/>
<path d="M190 48 Q160 22 130 6 Q170 12 200 36Z" fill="url(#gSteel)" ${O}/>
<path d="M196 48 Q220 64 232 86 Q206 72 186 56Z" fill="url(#gSteel)" ${O}/>
<rect x="176" y="36" width="26" height="22" rx="4" fill="url(#gDark)" ${O}/>
<path d="M150 14 Q176 24 194 40" stroke="#e0e6ec" stroke-width="2" fill="none"/>`,
brass_knuckles:`
<path d="M60 28 Q60 14 74 14 H170 Q184 14 184 28 V44 Q184 58 170 58 H74 Q60 58 60 44Z" fill="url(#gGold)" ${O}/>
<circle cx="84" cy="36" r="11" fill="#14100a" ${O}/><circle cx="110" cy="36" r="11" fill="#14100a" ${O}/>
<circle cx="136" cy="36" r="11" fill="#14100a" ${O}/><circle cx="162" cy="36" r="11" fill="#14100a" ${O}/>
<path d="M70 58 Q122 92 176 58 Q166 76 122 80 Q80 78 70 58Z" fill="url(#gGold)" ${O}/>
<path d="M70 18 H174" stroke="#fff6c0" stroke-width="2.5" opacity=".8"/>
<path d="M78 14 l-4 -8 M104 14 l0 -9 M130 14 l0 -9 M156 14 l4 -8" stroke="#0a0a0c" stroke-width="5" stroke-linecap="round"/>`,
grenade_launcher:`
<path d="M4 44 L46 38 L50 56 L12 64 Q4 62 4 54Z" fill="url(#gDark)" ${O}/>
<rect x="46" y="34" width="54" height="22" rx="3" fill="url(#gDark)" ${O}/>
<rect x="96" y="22" width="60" height="44" rx="14" fill="url(#gOlive)" ${O}/>
<path d="M106 26v36M118 24v40M130 24v40M142 26v36" stroke="#34401a" stroke-width="3"/>
<rect x="156" y="32" width="70" height="24" rx="5" fill="url(#gSteel)" ${O}/>
<circle cx="226" cy="44" r="10" fill="#16181c" ${O}/>
<path d="M58 56 L72 56 L66 80 L54 78Z" fill="url(#pGrip)" ${O}/>
<path d="M72 56 Q76 68 88 64" fill="none" ${O}/>`,
slingshot:`
<path d="M110 88 V56 L80 14 M110 56 L140 14" stroke="#0a0a0c" stroke-width="16" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M110 88 V56 L80 14 M110 56 L140 14" stroke="url(#gWood)" stroke-width="10" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="102" y="66" width="16" height="18" fill="#5a2a20" ${O}/>
<path d="M80 14 Q110 50 186 40 M140 14 Q150 40 186 40" stroke="#c8202a" stroke-width="4" fill="none"/>
<circle cx="192" cy="40" r="9" fill="url(#gSteel)" ${O}/>`,
syringe_gun:`
<rect x="40" y="30" width="110" height="26" rx="6" fill="url(#gDark)" ${O}/>
<rect x="70" y="20" width="70" height="14" rx="6" fill="#9af0ff" opacity=".85" ${O}/>
<rect x="74" y="24" width="40" height="6" fill="#3ad07a"/>
<path d="M150 36 H206 V50 H150Z" fill="#e8f4f8" ${O}/>
<path d="M160 36v14M172 36v14M184 36v14M196 36v14" stroke="#7aa0b0" stroke-width="1.5"/>
<path d="M206 41 H236 L238 43 L236 45 H206Z" fill="url(#gBlade)" stroke="#0a0a0c" stroke-width="1.5"/>
<path d="M60 56 L80 56 L74 84 L54 82Z" fill="url(#pGrip)" ${O}/>
<path d="M80 56 Q84 68 96 64" fill="none" ${O}/>
<path d="M40 43 H20" stroke="#0a0a0c" stroke-width="8"/><rect x="10" y="34" width="12" height="18" rx="2" fill="url(#gSteel)" ${O}/>`,
taser:`
<path d="M40 30 H170 Q184 30 184 42 V52 H40Z" fill="#e8c12a" ${O}/>
<path d="M46 35 H176" stroke="#fff0a0" stroke-width="3" opacity=".8"/>
<rect x="100" y="36" width="50" height="10" rx="2" fill="#1c1e22" ${O}/>
<path d="M56 52 L86 52 L78 86 L50 86Z" fill="#1c1e22" ${O}/>
<path d="M86 52 Q90 66 104 64" fill="none" ${O}/>
<rect x="184" y="34" width="14" height="16" fill="url(#gDark)" ${O}/>
<path d="M198 36 l10 -4 l-6 8 l12 -2 l-8 8 l14 0" stroke="#5fd7ff" stroke-width="3" fill="none" stroke-linejoin="round"/>
<path d="M198 46 l12 6 l-4 -8 l14 6" stroke="#bff0ff" stroke-width="2" fill="none"/>`,
acid_sprayer:`
<rect x="8" y="18" width="46" height="54" rx="20" fill="url(#gOlive)" ${O}/>
<path d="M16 28 v34" stroke="#b0c080" stroke-width="5" stroke-linecap="round" opacity=".7"/>
<circle cx="31" cy="45" r="11" fill="#ffd400" stroke="#0a0a0c" stroke-width="2"/>
<path d="M31 37 l7 13 h-14z" fill="#0a0a0c"/>
<path d="M54 40 H150 V56 H54Z" fill="url(#gDark)" ${O}/>
<path d="M76 56 L92 56 L86 82 L70 80Z" fill="url(#pGrip)" ${O}/>
<rect x="150" y="42" width="56" height="11" fill="url(#gSteel)" ${O}/>
<path d="M206 38 h10 v19 h-10z" fill="url(#gDark)" ${O}/>
<path d="M216 42 q12 -6 22 2 q-10 8 -22 6z" fill="#9af04a" opacity=".9"/>
<circle cx="230" cy="58" r="3" fill="#9af04a"/><circle cx="222" cy="64" r="2" fill="#9af04a"/>`,
dynamite:`
<g transform="rotate(-12 120 50)">
<rect x="60" y="30" width="130" height="18" rx="7" fill="url(#gRed)" ${O}/>
<rect x="60" y="48" width="130" height="18" rx="7" fill="url(#gRed)" ${O}/>
<rect x="60" y="66" width="130" height="18" rx="7" fill="url(#gRed)" ${O}/>
<rect x="96" y="28" width="12" height="58" fill="#c9b08a" ${O}/><rect x="146" y="28" width="12" height="58" fill="#c9b08a" ${O}/>
<path d="M66 36 H184 M66 54 H184 M66 72 H184" stroke="#ff9a88" stroke-width="2" opacity=".7"/>
<path d="M190 57 Q214 50 210 30 Q206 16 222 10" stroke="#2a2016" stroke-width="3" fill="none"/>
<circle cx="224" cy="9" r="8" fill="url(#gFire)"/><circle cx="224" cy="9" r="3" fill="#fff6c0"/></g>`
});
delete W.cleaver_x;
