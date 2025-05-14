const mongoose = require('mongoose');
const { Schema } = mongoose;

const PrescriptionSchema = new Schema({
  // 1. CORE PRESCRIPTION INFO
  prescriptionInfo: {
    type: {
      type: String,
      enum: ['Regular', 'Emergency', 'Hospital', 'Discharge', 'Renewal'],
      required: true,
      default: 'Regular'
    },
    status: {
      type: String,
      enum: ['Active', 'Completed', 'Cancelled', 'Expired', 'Pending'],
      default: 'Pending'
    },
    date: { 
      type: Date, 
      required: true,
      default: Date.now 
    },
    time: {
      type: String,
      required: true,
      default: () => new Date().toTimeString().slice(0, 5),
      match: /^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/  // HH:MM format
    },
    validityDays: {
      type: Number,
      min: 1,
      default: 30
    }, 
    notes: String
  },

  // 2. consultation REFERENCE
  consultation: {
    type: Schema.Types.ObjectId,
    required: true,
    index: true
  },
 
  // 3. PRESCRIBER INFO
  //prescriber: {
   // type: Schema.Types.ObjectId,
   // ref: 'User',  
   // required: true
  //},

  // 4. MEDICATION DETAILS (Array for multiple medications)
  medications: [{
    medication: {
      type: Schema.Types.ObjectId,
      ref: 'Medication',
      //required: true
    },
    dosage: {
      strength: String,       // "500mg"
      form: String,          // "tablet", "liquid", etc.
      frequency: String,     // "Twice daily"
      duration: String,      // "7 days"
      route: String,         // "Oral", "IV", etc.
      timing: String,        // "Morning and evening"
      asNeeded: Boolean,     // PRN medication
      instructions: String   // "Take with food"
    },
    quantity: {
      prescribed: Number,    // Total units prescribed
      dispensed: Number      // Actual units dispensed
    },
    refills: {
      allowed: Number,
      remaining: Number
    }
  }],

  // 5. ADDITIONAL CLINICAL CONTEXT
  clinicalContext: {
    diagnosis: String,
    icdCode: String,         // ICD-11 code
    priority: {
      type: String,
      enum: ['Routine', 'Urgent', 'STAT']
    }
  },

  // 6. PHARMACY INFO
  pharmacy: {
    dispensed: Boolean,
    dispenseDate: Date,
    dispensingPharmacy: {
      type: Schema.Types.ObjectId,
      ref: 'Pharmacy'
    }
  },

  // 7. AUDIT TRAIL
  history: [{
    action: String,         // "Created", "Modified", "Dispensed"
    performedBy:String,
    timestamp: {
      type: Date,
      default: Date.now
    },
    notes: String
  }]
},
{pdfPath: String}
, {
  timestamps: true,
  toJSON: { virtuals: true }
});


module.exports = mongoose.model('Prescription', PrescriptionSchema);

