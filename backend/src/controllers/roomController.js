const Room = require('../models/Room');
const { redisClient } = require('../config/redis');

const CACHE_KEY = 'rooms:all';
const CACHE_TTL_SECONDS = 30;

// CREATE
exports.createRoom = async (req, res, next) => {
  try {
    const room = await Room.create(req.body);
    await redisClient.del(CACHE_KEY); // invalidate cache
    res.status(201).json(room);
  } catch (err) {
    next(err);
  }
};

// READ (list) - cache-aside pattern using Redis
exports.getRooms = async (req, res, next) => {
  try {
    const cached = await redisClient.get(CACHE_KEY);
    if (cached) {
      return res.json({ source: 'cache', data: JSON.parse(cached) });
    }

    const rooms = await Room.find();
    await redisClient.set(CACHE_KEY, JSON.stringify(rooms), {
      EX: CACHE_TTL_SECONDS,
    });
    res.json({ source: 'db', data: rooms });
  } catch (err) {
    next(err);
  }
};

// READ (single)
exports.getRoomById = async (req, res, next) => {
  try {
    const room = await Room.findById(req.params.id);
    if (!room) return res.status(404).json({ message: 'Room not found' });
    res.json(room);
  } catch (err) {
    next(err);
  }
};

// UPDATE
exports.updateRoom = async (req, res, next) => {
  try {
    const room = await Room.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });
    if (!room) return res.status(404).json({ message: 'Room not found' });
    await redisClient.del(CACHE_KEY);
    res.json(room);
  } catch (err) {
    next(err);
  }
};

// DELETE
exports.deleteRoom = async (req, res, next) => {
  try {
    const room = await Room.findByIdAndDelete(req.params.id);
    if (!room) return res.status(404).json({ message: 'Room not found' });
    await redisClient.del(CACHE_KEY);
    res.json({ message: 'Room deleted' });
  } catch (err) {
    next(err);
  }
};
