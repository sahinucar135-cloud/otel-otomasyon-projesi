require('dotenv').config();
const amqp = require('amqplib');

const RABBITMQ_URL = process.env.RABBITMQ_URL || 'amqp://localhost:5672';
const QUEUE = process.env.RABBITMQ_QUEUE || 'reservation_created';

async function run() {
  const connection = await amqp.connect(RABBITMQ_URL);
  const channel = await connection.createChannel();
  await channel.assertQueue(QUEUE, { durable: true });

  console.log('Waiting for messages on queue:', QUEUE);

  channel.consume(QUEUE, (msg) => {
    if (msg !== null) {
      const reservation = JSON.parse(msg.content.toString());
      console.log('Received reservation.created event:', reservation);
      // Here you could trigger an email/notification, etc.
      channel.ack(msg);
    }
  });
}

run().catch((err) => {
  console.error('Consumer error:', err.message);
  process.exit(1);
});
