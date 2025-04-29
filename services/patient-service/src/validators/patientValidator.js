const { body, validationResult } = require('express-validator');

const patientValidationRules = () => [
  body('firstName').notEmpty().withMessage('First name is required'),
  body('lastName').notEmpty().withMessage('Last name is required'),
  body('email').isEmail().withMessage('Valid email is required'),
  body('gender').isIn(['Male', 'Female', 'Other']).withMessage('Invalid gender'),
  body('dob').isDate().withMessage('Valid date of birth is required'),
  body('phoneNumber').optional().isMobilePhone().withMessage('Valid phone number required')
];

const medicalHistoryValidationRules = () => [
  body('patientId').notEmpty().withMessage('Patient ID is required'),
  body('bloodPressure').optional().matches(/^\d+\/\d+$/).withMessage('Format: 120/80'),
  body('bodyTemperature').optional().isFloat({ min: 30, max: 45 }).withMessage('Invalid body temperature'),
  body('weight').optional().isFloat({ min: 1, max: 300 }).withMessage('Invalid weight'),
  body('height').optional().isFloat({ min: 30, max: 250 }).withMessage('Invalid height')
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