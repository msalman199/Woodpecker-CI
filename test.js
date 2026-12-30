const app = require('./app');

function runTests() {
  console.log('Running tests...');
  
  // Intentionally failing test
  console.log('✗ This test is designed to fail');
  process.exit(1);
}

runTests();
