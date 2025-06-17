// const express = require('express');
// const router = express.Router();
// const consultationController = require('../controllers/consultationController');

// router.post('/', consultationController.createConsultation);
// router.get('/', consultationController.getAllConsultations);
// router.get('/search', consultationController.searchConsultations);
// router.get('/filter', consultationController.filterConsultations);
// router.get('/patient/:patientId', consultationController.getConsultationsByPatient);
// router.get('/:id', consultationController.getConsultationById);
// router.put('/:id', consultationController.updateConsultation);
// router.delete('/:id', consultationController.deleteConsultation);
// router.get('/:id/export', consultationController.exportConsultationAsPDF);

// module.exports = router;



const express = require('express');

const router = express.Router();

const consultationController = require('../controllers/consultationController');

const auth = require('../middlewares/auth');

const { 
  hasPermission, 
  CONSULTATION, 
  CONSULTATION_FILTERS, 

  isStaff,
  isDoctor 
} = require('../middlewares/permission');

// Appliquer l'authentification et vérification staff à toutes les routes
router.use(auth.verifyToken);
router.use(isStaff);

// Routes principales consultations
router.post('/', 
  hasPermission(CONSULTATION.CREATE), 
  consultationController.createConsultation);

router.get('/', 
  hasPermission(CONSULTATION.VIEW), 
  consultationController.getAllConsultations);

router.get('/:id', 
  hasPermission(CONSULTATION.VIEW), 
  consultationController.getConsultationById);

router.put('/:id', 
  hasPermission(CONSULTATION.UPDATE), 
  consultationController.updateConsultation);

router.delete('/:id', 
  hasPermission(CONSULTATION.DELETE), 
  consultationController.deleteConsultation);

// Routes de recherche et filtrage
router.get('/search', 
  hasPermission(CONSULTATION.SEARCH), 
  consultationController.searchConsultations);

router.get('/filter', 
  hasPermission(CONSULTATION_FILTERS.FILTER_BY_DATE), 
  consultationController.filterConsultations);

router.get('/patient/:patientId', 
  hasPermission(CONSULTATION_FILTERS.FILTER_BY_PATIENT), 
  consultationController.getConsultationsByPatient);

// Routes d'export (accès restreint aux docteurs)
router.get('/:id/export', 
  isDoctor,
  hasPermission(CONSULTATION.EXPORT), 
  consultationController.exportConsultationAsPDF);




module.exports = router;