const fs = require('fs');

// 1. Extract all functions defined in JS files
const jsFiles = ['js/app.js', 'js/db.js', 'js/accounting.js', 'js/financial.js', 'js/reports.js'];
let definedFunctions = new Set();

// Add some built-in or global functions
definedFunctions.add('alert');
definedFunctions.add('confirm');
definedFunctions.add('console.log');
definedFunctions.add('setTimeout');
definedFunctions.add('setInterval');

jsFiles.forEach(file => {
  if (fs.existsSync(file)) {
    const content = fs.readFileSync(file, 'utf8');
    // Match 'function foo(' or 'async function foo('
    const regex = /(?:async\s+)?function\s+([a-zA-Z0-9_]+)\s*\(/g;
    let match;
    while ((match = regex.exec(content)) !== null) {
      definedFunctions.add(match[1]);
    }
    // Match 'foo = function' or 'foo = async function' or 'foo = () =>' or 'foo = async () =>'
    const regex2 = /(?:const|let|var)\s+([a-zA-Z0-9_]+)\s*=\s*(?:async\s+)?(?:function|\([^)]*\)\s*=>)/g;
    while ((match = regex2.exec(content)) !== null) {
      definedFunctions.add(match[1]);
    }
  }
});

// 2. Extract all onclick/onchange/onsubmit attributes from HTML
const htmlContent = fs.readFileSync('pos.html', 'utf8');
// match onclick="funcName("
const attrRegex = /on[a-z]+=\"([a-zA-Z0-9_]+)\(/g;
let calledFunctions = new Set();
let matchHtml;
while ((matchHtml = attrRegex.exec(htmlContent)) !== null) {
  calledFunctions.add(matchHtml[1]);
}

// 3. Find HTML calls that are not defined
let missingHtml = [];
calledFunctions.forEach(func => {
  if (!definedFunctions.has(func)) {
    missingHtml.push(func);
  }
});

console.log('--- Missing functions called from HTML ---');
console.log(missingHtml);

// 4. Also check for standard undefined calls within app.js itself (basic heuristic)
const appContent = fs.readFileSync('js/app.js', 'utf8');
const callRegex = /([a-zA-Z0-9_]+)\(/g;
let callsInApp = new Set();
let matchCall;
while ((matchCall = callRegex.exec(appContent)) !== null) {
  callsInApp.add(matchCall[1]);
}

// Ignore JS built-ins
const builtIns = new Set(['require', 'if', 'for', 'while', 'switch', 'catch', 'Math', 'Date', 'String', 'Number', 'Boolean', 'Array', 'Object', 'Promise', 'setTimeout', 'setInterval', 'clearTimeout', 'clearInterval', 'console', 'document', 'window', 'localStorage', 'sessionStorage', 'JSON', 'parseFloat', 'parseInt', 'isNaN', 'isFinite', 'encodeURIComponent', 'decodeURIComponent', 'alert', 'confirm', 'prompt', 'fetch', 'then', 'catch', 'finally', 'map', 'filter', 'reduce', 'forEach', 'some', 'every', 'find', 'findIndex', 'includes', 'indexOf', 'lastIndexOf', 'join', 'split', 'slice', 'splice', 'push', 'pop', 'shift', 'unshift', 'sort', 'reverse', 'concat', 'slice', 'substring', 'substr', 'replace', 'match', 'search', 'toLowerCase', 'toUpperCase', 'trim', 'padStart', 'padEnd', 'startsWith', 'endsWith', 'keys', 'values', 'entries', 'assign', 'hasOwnProperty', 'isPrototypeOf', 'propertyIsEnumerable', 'toString', 'toLocaleString', 'valueOf', 'getElementById', 'createElement', 'appendChild', 'removeChild', 'replaceChild', 'insertBefore', 'querySelector', 'querySelectorAll', 'getAttribute', 'setAttribute', 'removeAttribute', 'classList', 'add', 'remove', 'toggle', 'contains', 'focus', 'blur', 'click', 'submit', 'reset', 'preventDefault', 'stopPropagation', 'exec', 'test']);

let missingInApp = [];
callsInApp.forEach(func => {
  if (!definedFunctions.has(func) && !builtIns.has(func)) {
    // Basic filter to remove method calls like .toLowerCase() that might slip in if regex isn't perfect, 
    // but the regex captures just the word before '('. We'll just print them all and analyze manually.
    missingInApp.push(func);
  }
});

console.log('--- Potential missing functions called in app.js ---');
console.log(missingInApp.filter(f => !f.match(/^[A-Z]/))); // ignore constructors
