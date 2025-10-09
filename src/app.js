const express = require('express');
const { Kafka } = require('kafkajs');
const winston = require('winston');
const { v4: uuidv4 } = require('uuid');

// Initialize Express app
const app = express();
const PORT = process.env.PORT || 3000;

// Configure Winston logger
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console()
  ]
});

// Middleware for JSON parsing
app.use(express.json());

// Request logging middleware
app.use((req, res, next) => {
  const requestId = uuidv4();
  req.requestId = requestId;
  
  const logData = {
    requestId,
    method: req.method,
    url: req.url,
    userAgent: req.get('User-Agent'),
    ip: req.ip,
    timestamp: new Date().toISOString()
  };
  
  logger.info('Incoming request', logData);
  next();
});

// Initialize Kafka
const kafka = new Kafka({
  clientId: 'hello-world-api',
  brokers: [process.env.KAFKA_BROKER || 'localhost:9092']
});

const producer = kafka.producer();

// Connect to Kafka on startup
async function connectKafka() {
  try {
    await producer.connect();
    logger.info('Connected to Kafka');
  } catch (error) {
    logger.error('Failed to connect to Kafka:', error);
  }
}

// Health check endpoint
app.get('/healthcheck', (req, res) => {
  const response = { status: 'healthy', timestamp: new Date().toISOString() };
  
  logger.info('Health check requested', {
    requestId: req.requestId,
    response: response
  });
  
  res.status(200).json(response);
});

// Hello World endpoint
app.get('/hello', (req, res) => {
  const response = { message: 'Hello World!' };
  
  logger.info('Hello endpoint called', {
    requestId: req.requestId,
    response: response
  });
  
  res.status(200).json(response);
});

// Current time endpoint with Kafka publishing
app.get('/current_time', async (req, res) => {
  const name = req.query.name || 'Anonymous';
  const timestamp = Math.floor(Date.now() / 1000);
  const response = {
    timestamp: timestamp,
    message: `Hello ${name}`
  };
  
  try {
    // Publish to Kafka topic
    await producer.send({
      topic: 'events',
      messages: [{
        key: req.requestId,
        value: JSON.stringify({
          timestamp: timestamp,
          message: `Hello ${name}`,
          requestId: req.requestId,
          endpoint: '/current_time'
        })
      }]
    });
    
    logger.info('Message published to Kafka', {
      requestId: req.requestId,
      topic: 'events',
      message: response
    });
  } catch (error) {
    logger.error('Failed to publish to Kafka', {
      requestId: req.requestId,
      error: error.message
    });
  }
  
  logger.info('Current time endpoint called', {
    requestId: req.requestId,
    name: name,
    response: response
  });
  
  res.status(200).json(response);
});

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error('Unhandled error', {
    requestId: req.requestId,
    error: err.message,
    stack: err.stack
  });
  
  res.status(500).json({
    error: 'Internal Server Error',
    requestId: req.requestId
  });
});

// 404 handler
app.use((req, res) => {
  logger.warn('Route not found', {
    requestId: req.requestId,
    method: req.method,
    url: req.url
  });
  
  res.status(404).json({
    error: 'Not Found',
    requestId: req.requestId
  });
});

// Graceful shutdown
process.on('SIGTERM', async () => {
  logger.info('SIGTERM received, shutting down gracefully');
  await producer.disconnect();
  process.exit(0);
});

process.on('SIGINT', async () => {
  logger.info('SIGINT received, shutting down gracefully');
  await producer.disconnect();
  process.exit(0);
});

// Start server
async function startServer() {
  await connectKafka();
  
  app.listen(PORT, '0.0.0.0', () => {
    logger.info(`Server running on port ${PORT}`);
  });
}

startServer().catch(error => {
  logger.error('Failed to start server:', error);
  process.exit(1);
});
