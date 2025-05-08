const express = require('express');

const dotenv = require('dotenv');
const connectDB = require('./database/database');
const prescriptionRoutes = require('./routes/prescriptionRoutes');
const path = require('path');
const medicationRoutes = require('./routes/medicationRoutes');
const errorHandler = require('./middlewares/errorMiddleware');

dotenv.config({ path: 'src/config/.env' });

const app = express();
const PORT = process.env.PORT;
app.use(express.json());

// Routes
app.use('/api/prescriptions', prescriptionRoutes);
// Servir les fichiers PDF
app.use('/prescriptions', express.static(path.join(__dirname, 'storage/prescription')));
app.use('/api/medications', medicationRoutes);

// Error handling
app.use(errorHandler);


async function startServer() {
    try {
      console.log('ewll enter db');

      await connectDB();
      
      app.listen(PORT, () => {
        console.log(` Prescription Service running on port ${PORT}`);
      });
    } catch (error) {
      console.error(' Failed to start server:', error);
      process.exit(1);
    }
  }
  
  startServer();