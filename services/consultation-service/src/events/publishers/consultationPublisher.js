const { publishEvent } = require('../../utils/rabbit');
const PatientCache = require('../../services/cacheService');
const axios = require('axios');


exports.publishConsultationCreated = async (consultation) => {
  try {
     const response = await axios.get(
              `http://localhost:8002/api/patients/${consultation.patientId}`
            );
                console.log('Response from patient-service:', response.data);  

    await publishEvent(

      'consultation.created',
      `consultation.${consultation._id}`,
      {
        consultationId: consultation._id,
        patientId: consultation.patientId,
       patientName: response.data.firstName + ' ' + response.data.lastName, 
       patientEmail: response.data.email, 
        status: consultation.status,
        date: consultation.date,
        type: consultation.type,
      


      }


    );

 //   logger.info(`Published consultation.created event for ${consultation._id}`);
  } catch (error) {
   // logger.error(`Failed to publish consultation event: ${error.message}`);
    throw error;
  }
};

exports.publishConsultationUpdated = async (consultation) => {
  await publishEvent(
    'consultation.updated',
    `consultation.${consultation.patientId}`,
    {
      consultationId: consultation._id,
      changes: consultation.changes
    }
  );
};