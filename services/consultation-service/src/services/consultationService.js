const Consultation = require('../models/Consultation');

class ConsultationService {
  async createConsultation(data) {
    const consultation = new Consultation(data);
    return await consultation.save();
  }

  async getConsultationById(id) {
    return await Consultation.findById(id);
  }

  async getConsultationsByPatient(patientId) {
    return await Consultation.find({ patientId }).sort({ date: -1 });
  }

  async getAllConsultations(filter = {}) {
    return await Consultation.find(filter).sort({ date: -1 });
  }

  async updateConsultation(id, data) {
    return await Consultation.findByIdAndUpdate(id, data, { new: true });
  }

  async deleteConsultation(id) {
    const result = await Consultation.findByIdAndDelete(id);
    return !!result;
  }

  async searchConsultations(query) {
    return await Consultation.find({
      $or: [
        { type: { $regex: query, $options: 'i' } },
        { notes: { $regex: query, $options: 'i' } },
        { diagnosis: { $regex: query, $options: 'i' } }
      ]
    });
  }

  async filterConsultations(criteria) {
    const filter = {};
    
    if (criteria.patientId) filter.patientId = criteria.patientId;
    if (criteria.status) filter.status = criteria.status;
    if (criteria.type) filter.type = criteria.type;
    if (criteria.dateFrom || criteria.dateTo) {
      filter.date = {};
      if (criteria.dateFrom) filter.date.$gte = new Date(criteria.dateFrom);
      if (criteria.dateTo) filter.date.$lte = new Date(criteria.dateTo);
    }
    if (criteria.isEmergency !== undefined) {
      filter.isEmergency = criteria.isEmergency;
    }

    return this.getAllConsultations(filter);
  }

  // À implémenter séparément
  async exportConsultationAsPDF(id) {
    throw new Error('PDF export not implemented yet');
  }
}

module.exports = new ConsultationService();