const express = require('express');
const dotenv = require('dotenv');
const connectDB = require('./database/database');
const consultationRoutes = require('./routes/consultationRoutes');
const errorHandler = require('./middlewares/errorMiddleware');

// Load env vars
dotenv.config({ path: './config/.env' });

const app = express();
const PORT = process.env.PORT || 8003; // Changement du port par défaut

// Middleware
app.use(express.json());

// Routes
app.use('/api/consultations', consultationRoutes); // Changement du point de terminaison

// Error handling
app.use(errorHandler);

// Start server
async function startServer() {
  try {
    await connectDB();
    
    app.listen(PORT, () => {
      console.log(` Consultation Service running on port ${PORT}`);
    });
  } catch (error) {
    console.error(' Failed to start server:', error);
    process.exit(1);
  }
}

startServer();