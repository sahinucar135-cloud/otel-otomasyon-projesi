const Reservation = require('../models/Reservation');
const { publishReservationCreated } = require('../config/rabbitmq');

exports.createReservation = async (req, res, next) => {
  try {
    const reservation = await Reservation.create(req.body);
    // Publish event to RabbitMQ so other services (e.g. notifications) can react
    publishReservationCreated(reservation);
    res.status(201).json(reservation);
  } catch (err) {
    next(err);
  }
};

exports.getReservations = async (req, res, next) => {
  try {
    const reservations = await Reservation.find()
      .populate('room')
      .populate('customer');
    res.json(reservations);
  } catch (err) {
    next(err);
  }
};

exports.getReservationById = async (req, res, next) => {
  try {
    const reservation = await Reservation.findById(req.params.id)
      .populate('room')
      .populate('customer');
    if (!reservation) return res.status(404).json({ message: 'Reservation not found' });
    res.json(reservation);
  } catch (err) {
    next(err);
  }
};

exports.updateReservation = async (req, res, next) => {
  try {
    const reservation = await Reservation.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });
    if (!reservation) return res.status(404).json({ message: 'Reservation not found' });
    res.json(reservation);
  } catch (err) {
    next(err);
  }
};

exports.deleteReservation = async (req, res, next) => {
  try {
    const reservation = await Reservation.findByIdAndDelete(req.params.id);
    if (!reservation) return res.status(404).json({ message: 'Reservation not found' });
    res.json({ message: 'Reservation deleted' });
  } catch (err) {
    next(err);
  }
};
