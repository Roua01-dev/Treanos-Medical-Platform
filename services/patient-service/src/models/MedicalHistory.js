const mongoose = require('mongoose');

const MedicalHistorySchema = new mongoose.Schema({
  patientId: { 
    type: mongoose.Schema.Types.ObjectId, 
    ref: 'Patient', 
    required: true 
  },
  bloodGlucoseLevel: { type: Number },
  heartRate: { type: Number },
  oxygenSaturation: { type: Number },
  bloodPressure: { type: String }, // Format: "120/80"
  respiratoryRate: { type: Number },
  bodyTemperature: { type: Number }, // In Celsius
  weight: { type: Number }, // In kg
  height: { type: Number }, // In cm
  chronicDiseases: [{ type: String }],
  allergies: [{ type: String }],
  smokingStatus: { 
    type: String, 
    enum: ['Non-smoker', 'Ex-smoker', 'Smoker'] 
  },
  alcoholConsumption: { 
    type: String, 
    enum: ['Never', 'Occasionally', 'Regularly'] 
  },
  currentMedications: [{ 
    name: String,
    dosage: String,
    frequency: String 
  }]
}, { timestamps: true });

module.exports = mongoose.model('MedicalHistory', MedicalHistorySchema);