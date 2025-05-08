const express = require('express');
const router = express.Router();
const prescriptionController = require('../controllers/prescriptionController');

router.post('/', prescriptionController.createPrescription);
router.get('/', prescriptionController.getAllPrescriptions);
router.get('/search', prescriptionController.searchPrescriptions);
router.get('/:id', prescriptionController.getPrescriptionById);
router.put('/:id', prescriptionController.updatePrescription);
router.delete('/:id', prescriptionController.deletePrescription);
router.get('/:id/export', prescriptionController.exportPrescriptionAsPDF);
//router.post('/:id/send', prescriptionController.sendPrescriptionByEmail);

module.exports = router;