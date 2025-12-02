const express = require('express');
const multer = require('multer');
const { v4: uuidv4 } = require('uuid');
const path = require('path');

const app = express();

// Middleware
app.use(express.json()); // For parsing JSON requests (optional here)
app.use(express.urlencoded({ extended: true })); // Important for parsing form-data text fields

// Setup multer for file uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, 'uploads/'),
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, uuidv4() + ext); // Unique filename
  }
});
const upload = multer({ storage });

// In-memory storage for activities
let activities = [];

// GET /activities
app.get('/activities', (req, res) => {
  res.json(activities);
});

// POST /activities (with image upload)
app.post('/activities', upload.single('image'), (req, res) => {
  try {
    const { latitude, longitude, timestamp } = req.body;

    // Validate required fields
    if (!latitude || !longitude || !timestamp) {
      return res.status(400).json({ error: 'latitude, longitude, and timestamp are required' });
    }

    const activity = {
      id: uuidv4(),
      latitude: latitude.toString(),
      longitude: longitude.toString(),
      timestamp,
      imageUrl: req.file ? `/uploads/${req.file.filename}` : null
    };

    activities.push(activity);
    res.status(201).json(activity);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

// DELETE /activities/:id
app.delete('/activities/:id', (req, res) => {
  const id = req.params.id;
  const initialLength = activities.length;
  activities = activities.filter(a => a.id !== id);
  if (activities.length === initialLength) {
    return res.status(404).json({ error: 'Activity not found' });
  }
  res.json({ success: true });
});

// Serve uploaded images
app.use('/uploads', express.static('uploads'));

// Start server
app.listen(3000, () => console.log('API running on http://localhost:3000'));
