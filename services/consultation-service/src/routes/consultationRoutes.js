const express = require('express');
const router = express.Router();
const consultationController = require('../controllers/consultationController');

router.post('/', consultationController.createConsultation);
router.get('/', consultationController.getAllConsultations);
router.get('/search', consultationController.searchConsultations);
router.get('/filter', consultationController.filterConsultations);
router.get('/patient/:patientId', consultationController.getConsultationsByPatient);
router.get('/:id', consultationController.getConsultationById);
router.put('/:id', consultationController.updateConsultation);
router.delete('/:id', consultationController.deleteConsultation);
router.get('/:id/export', consultationController.exportConsultationAsPDF);

module.exports = router;