const Prescription = require('../models/prescription');
const Medication = require('../models/Medication');
const PDFDocument = require('pdfkit');
const fs = require('fs');
const path = require('path');
const logger = require('../utils/logger');
function escapeRegex(text) {
  return text.replace(/[-[\]{}()*+?.,\\^$|#\s]/g, '\\$&');
}
class PrescriptionService {
  async createPrescription(data) {
    // Verify all medications exist
    for (const med of data.medications) {
      const exists = await Medication.exists({ _id: med.medication });
      if (!exists) {
        throw new Error(`Medication ${med.medication} not found`);
      }
    }
    
    const prescription = new Prescription(data);
    return await prescription.save();
  }

  async getPrescriptionById(id) {
    return await Prescription.findById(id)
      .populate('medications.medication');
  }

  async getAllPrescriptions() {
    return await Prescription.find()
      .sort({ 'prescriptionInfo.date': -1 });
  }


  async updatePrescription(id, data) {
    // Prepare history entry
   
  

    const update = {
      $set: data,
      $push: {
        history: {
          action: 'Modifié',
          performedBy: 'API',  // Texte simple au lieu d'un ObjectId
          
          notes: 'Mise à jour effectuée'
        }
      }
    };
   
  
    return await Prescription.findByIdAndUpdate(
      id, 
      update, 
      { 
        new: true,
        runValidators: false 
      }
    ).populate('medications.medication');
  }



  async deletePrescription(id) {
    const result = await Prescription.findByIdAndDelete(id);
    return !!result;
  }

 



 
  async searchPrescriptions(query) {
    const regex = new RegExp(escapeRegex(query), 'i');
    
    return await Prescription.find({
      $or: [
        { 'prescriptionInfo.type': regex },
        { 'clinicalContext.diagnosis': regex },
        { 'prescriptionInfo.notes': regex },
        { 'medications.dosage.instructions': regex }
      ]
    })
    //.populate('prescriber', 'name')
    .populate('medications.medication');
  }

 
 
  // async exportPrescriptionAsPDF(id) {
  //   const prescription = await this.getPrescriptionById(id);
  //   if (!prescription) {
  //     throw new Error('Prescription not found');
  //   }

  //   return new Promise((resolve, reject) => {
  //     try {
  //       const doc = new PDFDocument();
  //       const buffers = [];
        
  //       doc.on('data', buffers.push.bind(buffers));
  //       doc.on('end', () => resolve(Buffer.concat(buffers)));

  //       // PDF Content Generation
  //       this._generatePDFContent(doc, prescription);
  //       doc.end();
  //     } catch (error) {
  //       reject(error);
  //     }
  //   });
  // }



// _generatePDFContent(doc, prescription) {
//   // Configuration du document en format portrait (A5 ou demi-A4)
//   const mmToPoint = 2.83465;
//   const pageWidth = 148 * mmToPoint;  // A5 width (148mm)
//   const pageHeight = 255* mmToPoint; // A5 height (255mm)
//   doc.options.size = [pageWidth, pageHeight];

//   // Couleurs
//   const blueColor = '#1155cc';
//   const darkBlue = '#0d47a1';
//   const grayColor = '#757575';

//   // Marges et dimensions
//   const margin = 10 * mmToPoint;
//   const leftColWidth = 50 * mmToPoint;
//   const rightColWidth = pageWidth - leftColWidth - 2*margin;
//   const lineHeight = 5 * mmToPoint;

//   // -- Cadre bleu gauche (Informations médecin) --
//   doc.rect(margin, margin, leftColWidth, pageHeight - 2*margin)
//      .fill(blueColor);

//   // Contenu du cadre bleu (en blanc)
//   doc.fillColor('#ffffff')
//      .font('Helvetica-Bold')
//      .fontSize(11)
//      .text('Docteur CHAFI Sabeur', margin + 5, margin + 10, { 
//        width: leftColWidth - 10,
//        align: 'center'
//      });

//   doc.font('Helvetica')
//      .fontSize(9)
//      .text('Médecine Générale', margin + 5, margin + 25, {
//        width: leftColWidth - 10,
//        align: 'center'
//      })
//      .text('Av. H. Bourguiba', margin + 5, margin + 40, {
//        width: leftColWidth - 10,
//        align: 'center'
//      })
//      .text('Zéramdine 5040', margin + 5, margin + 50, {
//        width: leftColWidth - 10,
//        align: 'center'
//      });

//   // Coordonnées
//   doc.fontSize(8)
//      .text('GSM: 97 498 410', margin + 5, margin + 100, { width: leftColWidth - 10 })
//      .text('Tél.: 73 576 069', margin + 5, margin + 120, { width: leftColWidth - 10 })
//      .text('Fax: 73 576 478', margin + 5, margin + 140, { width: leftColWidth - 10 })
//      .text('E-mail:', margin + 5, margin + 160, { width: leftColWidth - 10 })
//      .text('roua@yahoo.fr', margin + 5, margin + 180, { width: leftColWidth - 10, lineBreak: false });


//   // Cadres C.C et I.U
//   doc.rect(margin + 5, margin + 200, leftColWidth - 10, 15)
//      .fill('#ffffff')
//      .fillColor(darkBlue)
//      .fontSize(8)
//      .text('C.C: 1/89888/64', margin + 10, margin + 205, { width: leftColWidth - 20 });

//   doc.rect(margin + 5, margin + 220, leftColWidth - 10, 15)
//      .fill('#ffffff')
//      .fillColor(grayColor)
//      .text('I.U:', margin + 10, margin + 225, { width: leftColWidth - 20 });

//   // -- Partie droite (Ordonnance) --
//   const rightColX = margin + leftColWidth + 10;

//   // En-tête droit (date et nom)
//   doc.fillColor(darkBlue)
//      .fontSize(10)
//      .text('Zéramdine, le 28/04/2025', rightColX+ 170, margin, {
//        width: rightColWidth,
//        align: 'right'
//      });

//   doc.font('Helvetica-Bold')
//      .fontSize(11)
//      .text('Nom: Yameb Chamski', rightColX+ 170, margin + 15, {
//        width: rightColWidth,
//         align: 'right'
//      });

//   // Ligne de séparation
//   doc.strokeColor('#dddddd')
//      .moveTo(rightColX, margin + 35)
//      .lineTo(pageWidth - margin, margin + 35)
//      .stroke();

//   // Titre Médications
//   doc.fillColor(darkBlue)
//      .fontSize(12)
//      .text('Médications:', rightColX, margin + 45, {
//        width: rightColWidth
//      });

//   // Liste des médicaments
//   let currentY = margin + 60;
//   prescription.medications.forEach(med => {
//     if (med.medication?.identification) {
//       doc.fillColor('#000000')
//          .font('Helvetica-Bold')
//          .fontSize(10)
//          .text(`- ${med.medication.identification.name} (${med.dosage.strength})`, 
//                rightColX, currentY, { width: rightColWidth });

//       currentY += lineHeight;

//       doc.font('Helvetica')
//          .text(`Posologie: ${med.dosage.frequency} pendant ${med.dosage.duration}`, 
//                rightColX + 5, currentY, { width: rightColWidth });

//       currentY += lineHeight;

//       doc.text(`Instructions: ${med.dosage.instructions}`, 
//                rightColX + 5, currentY, { width: rightColWidth });

//       currentY += lineHeight * 1.5;
//     }
//   });

//   // Signature
//   doc.strokeColor('#000000')
//      .moveTo(rightColX + rightColWidth - 50, pageHeight - margin - 15)
//      .lineTo(rightColX + rightColWidth, pageHeight - margin - 15)
//      .stroke();

//   doc.fillColor(grayColor)
//      .fontSize(7)
//      .text('Signature et cachet', rightColX + rightColWidth - 50, pageHeight - margin - 12, {
//        width: 50,
//        align: 'center'
//      });
// }











async exportPrescriptionAsPDF(id) {
  const prescription = await this.getPrescriptionById(id);
  if (!prescription) {
    throw new Error('Prescription not found');
  }

  return new Promise((resolve, reject) => {
    try {
      const doc = new PDFDocument({
        layout: 'landscape',
        size: [127 * 2.83465, 210 * 2.83465]
      });

      const buffers = [];
      doc.on('data', buffers.push.bind(buffers));
      doc.on('end', async () => {
        try {
          const pdfBuffer = Buffer.concat(buffers);
          
          // Chemin de stockage absolu correct
          const storageBase = path.resolve(__dirname, '../../storage/prescription');
          const prescriptionFolder = path.join(storageBase, id);
          
          // Créer le dossier s'il n'existe pas
          if (!fs.existsSync(prescriptionFolder)) {
            fs.mkdirSync(prescriptionFolder, { recursive: true });
          }
          
          const filename = `prescription-${id}.pdf`;
          const filePath = path.join(prescriptionFolder, filename);
          
          // Sauvegarder le fichier
          fs.writeFileSync(filePath, pdfBuffer);
          
          // Mettre à jour la prescription avec le chemin relatif
          await Prescription.findByIdAndUpdate(
            id,
            { pdfPath: `/prescriptions/${id}/${filename}` },
            { runValidators: false }
          );
          
          console.log('PDF saved at:', filePath); // Pour vérification
          resolve(pdfBuffer);
        } catch (saveError) {
          reject(saveError);
        }
      });

      this._generatePDFContent(doc, prescription);
      doc.end();
    } catch (error) {
      reject(error);
    }
  });
}


_generatePDFContent(doc, prescription) {
  const mmToPoint = 2.83465;
  const pageWidth = 210 * mmToPoint;
  const pageHeight = 110 * mmToPoint;

  const margin = 10 * mmToPoint;
  const leftColWidth = 55 * mmToPoint;
  const rightColWidth = pageWidth - leftColWidth - 2 * margin;
  const lineHeight = 5 * mmToPoint;

  const blueColor = '#1155cc';
  const darkBlue = '#0d47a1';
  const grayColor = '#757575';

  // Cadre gauche
  doc.rect(margin, margin, leftColWidth, pageHeight - 2 * margin)
    .fill(blueColor);

  doc.fillColor('#ffffff')
    .font('Helvetica-Bold')
    .fontSize(12)
    .text('Dr CHAFI Sabeur', margin + 5, margin + 10, {
      width: leftColWidth - 10,
      align: 'center'
    });

    doc.fillColor('#ffffff') // Blanc
    .font('Helvetica')    // Police normale (pas bold)
    .fontSize(11)         // Taille 11
    .text('Médecine Générale', margin + 5, margin + 30, { 
      width: leftColWidth - 10,
      align: 'center' 
    })
    .text('Av. H. Bourguiba', margin + 5, margin + 40, { 
      width: leftColWidth - 10,
      align: 'center' 
    })
    .text('Zéramdine 5040', margin + 5, margin + 50, { 
      width: leftColWidth - 10,
      align: 'center' 
    });
  doc.fontSize(10)
    .text('GSM: 97 498 410', margin + 5, margin + 90)
    .text('Tél.: 73 576 069', margin + 5, margin + 100)
    .text('Fax: 73 576 478', margin + 5, margin + 110)
    .text('roua@yahoo.fr', margin + 5, margin + 120, { width: leftColWidth - 10 });

  // C.C et I.U
  doc.rect(margin + 5, pageHeight - margin - 25, leftColWidth - 10, 10)
    .fill('#ffffff')
    .fillColor(darkBlue)
    .fontSize(7)
    .text('C.C: 1/89888/64', margin + 10, pageHeight - margin - 23, { width: leftColWidth - 20 });

  doc.rect(margin + 5, pageHeight - margin - 12, leftColWidth - 10, 10)
    .fill('#ffffff')
    .fillColor(grayColor)
    .text('I.U:', margin + 10, pageHeight - margin - 10, { width: leftColWidth - 20 });

  // Partie droite
  const rightColX = margin + leftColWidth + 10;

  doc.fillColor(darkBlue)
    .fontSize(9)
    .text('Zéramdine, le 28/04/2025', rightColX + 100, margin, {
      width: rightColWidth - 100,
      align: 'right'
    })
    .font('Helvetica-Bold')
    .text('Nom: Yameb Chamski', rightColX + 100, margin + 12, {
      width: rightColWidth - 100,
      align: 'right'
    });

  doc.strokeColor('#dddddd')
    .moveTo(rightColX, margin + 30)
    .lineTo(pageWidth - margin, margin + 30)
    .stroke();

  doc.fillColor(darkBlue)
    .fontSize(12)
    .text('Médications:', rightColX, margin + 3);

  // Liste médicaments
  let currentY = margin + 55;
  prescription.medications.forEach(med => {
    if (med.medication?.identification) {
      doc.fillColor('#000000')
        .font('Helvetica-Bold')
        .fontSize(11)
        .text(`- ${med.medication.identification.name} (${med.dosage.strength})`, rightColX, currentY, {
          width: rightColWidth
        });
      currentY += lineHeight;

      doc.font('Helvetica')
        .fontSize(10)
        .text(`Posologie: ${med.dosage.frequency} pendant ${med.dosage.duration}`, rightColX + 5, currentY);
      currentY += lineHeight;

      doc.text(`Instructions: ${med.dosage.instructions}`, rightColX + 5, currentY);
      currentY += lineHeight * 1.5;
    }
  });

  // Signature
  doc.strokeColor('#000000')
    .moveTo(pageWidth - margin - 60, pageHeight - margin - 15)
    .lineTo(pageWidth - margin, pageHeight - margin - 15)
    .stroke();

  doc.fillColor(grayColor)
    .fontSize(7)
    .text('Signature et cachet', pageWidth - margin - 60, pageHeight - margin - 12, {
      width: 60,
      align: 'center'
    });
}


}






   
 

module.exports = new PrescriptionService();

