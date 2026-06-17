const fs = require('fs');
const path = require('path');

const tipsPath = path.join(__dirname, '..', 'assets', 'education', 'tips.json');
const tips = JSON.parse(fs.readFileSync(tipsPath, 'utf8'));

console.log(`Total tips: ${tips.length}`);

const longTips = tips.filter(t => t.texto_corto.length > 130);
console.log(`Tips longer than 130 chars: ${longTips.length}`);

longTips.forEach((t, idx) => {
  console.log(`${idx + 1}. [${t.id}] (${t.texto_corto.length} chars): "${t.texto_corto}"`);
});
