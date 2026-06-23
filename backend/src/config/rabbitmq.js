const amqp = require('amqplib');

const RABBITMQ_URL = process.env.RABBITMQ_URL || 'amqp://localhost:5672';
const QUEUE = process.env.RABBITMQ_QUEUE || 'reservation_created';

let channel = null;

async function connectRabbitMQ() {
  try {
    const connection = await amqp.connect(RABBITMQ_URL);
    channel = await connection.createChannel();
    await channel.assertQueue(QUEUE, { durable: true });
    console.log('RabbitMQ connected, queue ready:', QUEUE);
  } catch (err) {
    console.error('RabbitMQ connection error:', err.message);
  }
}

function publishReservationCreated(reservation) {
  if (!channel) {
    console.warn('RabbitMQ channel not ready, skipping publish');
    return;
  }
  channel.sendToQueue(QUEUE, Buffer.from(JSON.stringify(reservation)), {
    persistent: true,
  });
  console.log('Published reservation.created event:', reservation._id);
}

module.exports = { connectRabbitMQ, publishReservationCreated, QUEUE };
