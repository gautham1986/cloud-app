const express = require('express');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// Database lekunda In-Memory storage (Future lo ikkada DB queries pedithe saripothundi)
let tasks = [
  { id: 1, title: 'Setup Basic App' },
  { id: 2, title: 'Prepare for Docker' }
];

// Health Check API (Kubernetes probes ki future lo upayogapaduthundi)
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', tier: 'Backend' });
});

// Get all tasks
app.get('/api/tasks', (req, res) => {
  res.json(tasks);
});

// Add a new task
app.post('/api/tasks', (req, res) => {
  const { title } = req.body;
  if (!title) {
    return res.status(400).json({ error: 'Title is required' });
  }
  const newTask = { id: Date.now(), title };
  tasks.unshift(newTask);
  res.status(201).json(newTask);
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Backend running on port ${PORT}`));


