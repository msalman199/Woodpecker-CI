const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Sample Web App v2.0!',
    version: process.env.APP_VERSION || '2.0.0',
    timestamp: new Date().toISOString(),
    features: ['enhanced-ui', 'better-performance']
  });
});

app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    version: process.env.APP_VERSION || '2.0.0',
    uptime: process.uptime()
  });
});

app.listen(port, () => {
  console.log(`App v2.0 running on port ${port}`);
});
