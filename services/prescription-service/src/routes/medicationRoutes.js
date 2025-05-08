const express = require('express');
const router = express.Router();

const medicationController = require('../controllers/medicationController');

// Routes doivent être dans cet ordre précis
router.post('/', medicationController.createMedication);


router.get('/', medicationController.getAllMedications);
router.get('/search', medicationController.searchMedications); // Doit venir avant /:id
router.get('/:id', medicationController.getMedicationById);
router.put('/:id', medicationController.updateMedication);
router.delete('/:id', medicationController.deleteMedication);

module.exports = router;