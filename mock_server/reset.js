// 데모 전에 groups / votes 를 비운다 (restaurants, reasons 는 그대로).
// 사용법: npm run reset  (json-server를 끈 상태에서 실행)
const fs = require('fs');
const path = require('path');

const file = path.join(__dirname, 'db.json');
const db = JSON.parse(fs.readFileSync(file, 'utf8'));
db.groups = [];
db.votes = [];
fs.writeFileSync(file, JSON.stringify(db, null, 2) + '\n');
console.log('groups / votes cleared');
