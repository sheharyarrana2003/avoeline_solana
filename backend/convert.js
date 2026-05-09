const bs58 = require('bs58');

const privateKeyBytes = [
  28,234,183,189,112,75,84,200,36,68,63,132,252,49,102,24,
  157,204,39,31,173,252,192,229,206,10,23,147,124,59,63,211,
  150,21,107,211,94,129,156,241,205,30,197,213,157,232,21,205,
  228,61,16,112,23,135,26,134,251,47,200,235,86,26,23,211
];

const base58PrivateKey = bs58.encode(Buffer.from(privateKeyBytes));
console.log('Base58 private key:', base58PrivateKey);