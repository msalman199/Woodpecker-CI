const express = require('express');
const app = express();
const port = process.env.PORT || 3000;
const environment = process.env.NODE_ENV || 'development';

app.get('/', (req, res) => {
    res.json({
        message: 'Hello from Multi-Environment Deployment!',
        environment: environment,
        version: process.env.APP_VERSION || '2.0.0',
        timestamp: new Date().toISOString()
    });
});

app.get('/health', (req, res) => {
    res.json({
        status: 'healthy',
        environment: environment
    });
});

app.listen(port, () => {
    console.log(`App running on port ${port} in ${environment} environment`);
});
