const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.json({ 
    message: 'Hello from Woodpecker CI Demo!',
    timestamp: new Date().toISOString(),
    version: '1.0.0'
  });
});

app.get('/health', (req, res) => {
  res.json({ status: 'healthy' });
});

if (require.main === module) {
  app.listen(port, () => {
    console.log(`Server running on port ${port}`);
  });
}

module.exports = app;

// Add a new endpoint
app.get('/version', (req, res) => {
  res.json({ 
    version: '1.0.1',
    build: process.env.CI_BUILD_NUMBER || 'local'
  });
});

app.get('/status', (req, res) => {
  res.json({ 
    status: 'running',
    uptime: process.uptime(),
    memory: process.memoryUsage()
  });
});

app.get('/status', (req, res) => {
  res.json({ 
    status: 'running',
    uptime: process.uptime(),
    memory: process.memoryUsage()
  });
});
