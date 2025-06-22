// Modifier le fichier validators/patientValidator.js
const { body, validationResult } = require('express-validator');

const patientValidationRules = () => [
  body('firstName').notEmpty().withMessage('First name is required'),
  body('lastName').notEmpty().withMessage('Last name is required'),
  body('email').isEmail().withMessage('Valid email is required'),
  body('gender').isIn(['Male', 'Female', 'Other']).withMessage('Invalid gender'),
  
  // 👈 CORRECTION: Accepter format ISO 8601 complet
  body('dob')
    .custom((value) => {
      const date = new Date(value);
      if (isNaN(date.getTime())) {
        throw new Error('Valid date of birth is required');
      }
      // Vérifier que la date n'est pas dans le futur
      if (date > new Date()) {
        throw new Error('Date of birth cannot be in the future');
      }
      return true;
    }),
  
  // 👈 CORRECTION: Rendre phoneNumber vraiment optionnel
  body('phoneNumber')
    .optional({ values: 'falsy' }) // Accepte null, undefined, ''
    .custom((value) => {
      // Si la valeur existe et n'est pas vide, valider le format
      if (value && value.trim() !== '') {
        // Validation plus souple pour les numéros internationaux
        const phoneRegex = /^[+]?[\d\s\-\(\)]+$/;
        if (!phoneRegex.test(value)) {
          throw new Error('Valid phone number required');
        }
      }
      return true;
    }),

  // 👈 AJOUT: Validation pour civilStatus
  body('civilStatus')
    .optional()
    .isIn(['Single', 'Married', 'Divorced', 'Widowed'])
    .withMessage('Invalid civil status'),
];

// Modifier validators/patientValidator.js - Section medicalHistoryValidationRules
const medicalHistoryValidationRules = () => [
  body('patientId').notEmpty().withMessage('Patient ID is required'),
  
  // 👈 CORRECTION: Rendre tous les champs numériques vraiment optionnels
  body('bloodGlucoseLevel')
    .optional({ values: 'falsy' }) // Accepte null, undefined, ''
    .isFloat({ min: 0, max: 1000 })
    .withMessage('Invalid blood glucose level'),
  
  body('heartRate')
    .optional({ values: 'falsy' })
    .isInt({ min: 30, max: 300 })
    .withMessage('Invalid heart rate'),
  
  body('oxygenSaturation')
    .optional({ values: 'falsy' })
    .isInt({ min: 0, max: 100 })
    .withMessage('Invalid oxygen saturation'),
  
  body('bloodPressure')
    .optional({ values: 'falsy' })
    .custom((value) => {
      if (value && value.trim() !== '') {
        if (!/^\d+\/\d+$/.test(value)) {
          throw new Error('Blood pressure format should be: 120/80');
        }
      }
      return true;
    }),
  
  body('respiratoryRate')
    .optional({ values: 'falsy' })
    .isInt({ min: 5, max: 60 })
    .withMessage('Invalid respiratory rate'),
  
  body('bodyTemperature')
    .optional({ values: 'falsy' })
    .isFloat({ min: 30, max: 45 })
    .withMessage('Invalid body temperature'),
  
  body('weight')
    .optional({ values: 'falsy' })
    .isFloat({ min: 1, max: 500 })
    .withMessage('Invalid weight'),
  
  body('height')
    .optional({ values: 'falsy' })
    .isFloat({ min: 30, max: 250 })
    .withMessage('Invalid height'),
  
  // 👈 AJOUT: Validation pour les nouveaux champs
  body('chronicDiseases')
    .optional()
    .isArray()
    .withMessage('Chronic diseases must be an array'),
  
  body('allergies')
    .optional()
    .isArray()
    .withMessage('Allergies must be an array'),
  
  body('smokingStatus')
    .optional()
    .isIn(['Non-smoker', 'Ex-smoker', 'Smoker'])
    .withMessage('Invalid smoking status'),
  
  body('alcoholConsumption')
    .optional()
    .isIn(['Never', 'Occasionally', 'Regularly'])
    .withMessage('Invalid alcohol consumption'),
  
  body('currentMedications')
    .optional()
    .isArray()
    .withMessage('Current medications must be an array'),
];

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  next();
};

module.exports = {
  patientValidationRules,
  medicalHistoryValidationRules,
  validate
};