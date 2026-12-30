const app = require('./app');
const http = require('http');

// Simple test function
function runTests() {
  console.log('Running tests...');
  
  // Test 1: Check if app exports correctly
  if (typeof app === 'function') {
    console.log('✓ App exports correctly');
  } else {
    console.log('✗ App export failed');
    process.exit(1);
  }
  
  // Test 2: Basic functionality test
  const server = app.listen(0, () => {
    const port = server.address().port;
    
    http.get(`http://localhost:${port}/health`, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try {
          const response = JSON.parse(data);
          if (response.status === 'healthy') {
            console.log('✓ Health check passed');
          } else {
            console.log('✗ Health check failed');
            process.exit(1);
          }
        } catch (error) {
          console.log('✗ Invalid JSON response');
          process.exit(1);
        }
        
        server.close(() => {
          console.log('All tests passed!');
          process.exit(0);
        });
      });
    }).on('error', (error) => {
      console.log('✗ HTTP request failed:', error.message);
      server.close();
      process.exit(1);
    });
  });
}

runTests();
