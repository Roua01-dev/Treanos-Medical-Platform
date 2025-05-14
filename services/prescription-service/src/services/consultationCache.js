class ConsultationCache {
  static consultations = new Map();

  static updateConsultation(consultationData) {
    if (consultationData?.consultationId) {
      ConsultationCache.consultations.set(
        consultationData.consultationId,
        consultationData
      );
    }
  }

  static getConsultation(consultationId) {
    return this.consultations.get(consultationId);
  }

 static getConsultationById(consultationId) {
    return ConsultationCache.consultations.get(consultationId);
  }


    static removeConsultation(consultationId) {
    ConsultationCache.consultations.delete(consultationId);
  }

  static clearCache() {
    ConsultationCache.consultations.clear();
  }

  

}

module.exports = ConsultationCache;