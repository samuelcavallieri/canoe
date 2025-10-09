const AWS = require('aws-sdk');

// Initialize CloudWatch Logs
const cloudwatch = new AWS.CloudWatchLogs();

exports.handler = async (event) => {
    console.log('Lambda function triggered by MSK event:', JSON.stringify(event, null, 2));
    
    try {
        // Process each record in the event
        for (const record of event.records) {
            const topic = record.topic;
            const partition = record.partition;
            const offset = record.offset;
            const timestamp = record.timestamp;
            
            // Parse the message value
            let messageData;
            try {
                const messageValue = Buffer.from(record.value, 'base64').toString('utf-8');
                messageData = JSON.parse(messageValue);
            } catch (parseError) {
                console.error('Failed to parse message:', parseError);
                messageData = { raw: record.value };
            }
            
            // Create structured log entry
            const logEntry = {
                timestamp: new Date().toISOString(),
                source: 'kafka-consumer-lambda',
                topic: topic,
                partition: partition,
                offset: offset,
                kafkaTimestamp: timestamp,
                message: messageData,
                eventId: event.eventId || 'unknown'
            };
            
            // Log to CloudWatch
            console.log('Processing Kafka message:', JSON.stringify(logEntry, null, 2));
            
            // Additional processing could be added here
            // For example: storing to database, triggering other services, etc.
            
            console.log(`Successfully processed message from topic ${topic}, partition ${partition}, offset ${offset}`);
        }
        
        return {
            statusCode: 200,
            body: JSON.stringify({
                message: 'Successfully processed Kafka messages',
                processedRecords: event.records.length
            })
        };
        
    } catch (error) {
        console.error('Error processing Kafka messages:', error);
        
        return {
            statusCode: 500,
            body: JSON.stringify({
                error: 'Failed to process Kafka messages',
                message: error.message
            })
        };
    }
};
