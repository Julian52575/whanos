const Befunge = require('befunge93');
let befunge = new Befunge();
const fileName = process.argv[2];
const fs = require('fs');
try {
    if (!fs.existsSync(fileName))
        throw new Error('File not found');
}
catch (err) {
    console.error(err);
    return;
}
const code = fs.readFileSync(fileName, 'utf8');

befunge.run(code).then((output) => {
        console.log(output);
    });