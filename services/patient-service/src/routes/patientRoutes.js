// const express = require('express');
// const router = express.Router();
// const patientController = require('../controllers/patientController');

// const auth = require('../middlewares/auth');
// const permissions = require('../middlewares/permissions');

// // Appliquer l'authentification à toutes les routes
// router.use(auth.verifyToken);
// router.use(auth.isStaff);

// // // Patient routes
// // router.get('/search', patientController.searchPatients);
// // router.get('/filter', patientController.filterPatients);
// // router.post('/', patientController.createPatient);
// // router.get('/', patientController.getAllPatients);
// // router.get('/:id', patientController.getPatientById);
// // router.get('/stats/monthly-count', patientController.getCurrentMonthPatientCount);

// // router.put('/:id', patientController.updatePatient);
// // router.delete('/:id', patientController.deletePatient);

// // // Medical history routes
// // router.post('/:patientId/medical-history', patientController.addMedicalHistory);
// // router.get('/:patientId/medical-history', patientController.getMedicalHistoryByPatientId);
// // router.put('/medical-history/:id', patientController.updateMedicalHistory);
// // router.delete('/medical-history/:id', patientController.deleteMedicalHistory);



// // router.get('/:patientId/medical-history/search', patientController.searchMedicalHistory);
// // //router.post('/sync', patientController.syncAllPatients);


// // Patient routes



// module.exports = router;

const express = require('express');
const router = express.Router();
const patientController = require('../controllers/patientController');
const auth = require('../middlewares/auth');
const { hasPermission, PATIENT, MEDICAL_HISTORY, isStaff } = require('../middlewares/permissions');

// Appliquer l'authentification et vérification staff à toutes les routes
router.use(auth.verifyToken);
router.use(isStaff);

// Routes patients
router.get('/search', hasPermission(PATIENT.SEARCH), patientController.searchPatients);
router.get('/filter', hasPermission(PATIENT.VIEW), patientController.filterPatients);
router.post('/', hasPermission(PATIENT.CREATE), patientController.createPatient);
router.get('/', hasPermission(PATIENT.VIEW), patientController.getAllPatients);
router.get('/:id', hasPermission(PATIENT.VIEW), patientController.getPatientById);
router.put('/:id', hasPermission(PATIENT.UPDATE), patientController.updatePatient);
router.delete('/:id', hasPermission(PATIENT.DELETE), patientController.deletePatient);

// Routes historique médical
router.post('/:patientId/medical-history', 
  hasPermission(MEDICAL_HISTORY.ADD), 
  patientController.addMedicalHistory);

router.get('/:patientId/medical-history', 
  hasPermission(MEDICAL_HISTORY.VIEW), 
  patientController.getMedicalHistoryByPatientId);

router.put('/medical-history/:id', 
  hasPermission(MEDICAL_HISTORY.UPDATE), 
  patientController.updateMedicalHistory);

router.delete('/medical-history/:id', 
  hasPermission(MEDICAL_HISTORY.DELETE), 
  patientController.deleteMedicalHistory);

router.get('/:patientId/medical-history/search', 
  hasPermission(MEDICAL_HISTORY.SEARCH), 
  patientController.searchMedicalHistory);

// Routes statistiques
// router.get('/stats/monthly-count', 
//   hasPermission(STATS.VIEW), 
//   patientController.getCurrentMonthPatientCount);

module.exports = router;