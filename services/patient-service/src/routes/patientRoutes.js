const express = require('express');
const router = express.Router();
const patientController = require('../controllers/patientController');

// Patient routes
router.get('/search', patientController.searchPatients);
router.get('/filter', patientController.filterPatients);
router.post('/', patientController.createPatient);
router.get('/', patientController.getAllPatients);
router.get('/:id', patientController.getPatientById);
router.get('/stats/monthly-count', patientController.getCurrentMonthPatientCount);

router.put('/:id', patientController.updatePatient);
router.delete('/:id', patientController.deletePatient);

// Medical history routes
router.post('/:patientId/medical-history', patientController.addMedicalHistory);
router.get('/:patientId/medical-history', patientController.getMedicalHistoryByPatientId);
router.put('/medical-history/:id', patientController.updateMedicalHistory);
router.delete('/medical-history/:id', patientController.deleteMedicalHistory);



router.get('/:patientId/medical-history/search', patientController.searchMedicalHistory);
//router.post('/sync', patientController.syncAllPatients);

module.exports = router;