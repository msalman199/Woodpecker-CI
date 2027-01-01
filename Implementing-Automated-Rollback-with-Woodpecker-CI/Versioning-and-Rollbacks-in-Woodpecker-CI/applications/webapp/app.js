const express = require('express');
const problematicModule = require('non-existent-module'); // intentional bug for this lab
const app = express();
const port = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Sample Web App v3.0!',
    version: process.env.APP_VERSION || '3.0.0',
    timestamp: new Date().toISOString(),
    features: ['problematic-feature', 'unstable-code']
  });
});

app.listen(port, () => {
  console.log(`App v3.0 running on port ${port}`);
});
