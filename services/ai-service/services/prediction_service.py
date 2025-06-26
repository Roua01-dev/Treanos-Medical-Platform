import logging
from typing import Dict, Any
from models.model_manager import ModelManager
from services.data_collector import DataCollector
from preprocessing.feature_engineer import FeatureEngineer
from config.config import Config
import time

logger = logging.getLogger(__name__)

class PredictionService:
    _instance = None
    _model_manager = None
    _data_collector = None
    _feature_engineer = None
    _initialized = False
    
    @classmethod
    def initialize(cls):
        if cls._initialized:
            return
        
        try:
            cls._model_manager = ModelManager(Config.MODEL_PATH)
            if not cls._model_manager.load_model():
                raise Exception("Impossible de charger le modèle")
            
            cls._data_collector = DataCollector()
            cls._feature_engineer = FeatureEngineer()
            
            cls._initialized = True
            logger.info("✅ PredictionService initialisé")
            
        except Exception as e:
            logger.error(f"❌ Erreur initialisation: {e}")
            raise
    
    @classmethod
    def predict_medications(cls, patient_id: str = None, 
                          consultation_data: Dict[str, Any] = None,
                          patient_data: Dict[str, Any] = None,
                          auth_token: str = None) -> Dict[str, Any]:
        if not cls._initialized:
            raise Exception("Service non initialisé")
        
        start_time = time.time()
        
        try:
            # Mode 1: Avec patient_id (récupérer depuis les services)
            if patient_id:
                logger.info(f"🔍 Collecte des données pour patient: {patient_id}")
                patient_info = cls._data_collector.get_patient_data(patient_id, auth_token)
                if not patient_info:
                    raise ValueError(f"Patient non trouvé: {patient_id}")
                
                medical_history = cls._data_collector.get_medical_history(patient_id, auth_token)
                
                # Calculer l'âge si nécessaire
                if 'age' not in patient_info and 'dob' in patient_info:
                    from datetime import datetime
                    dob = datetime.strptime(patient_info['dob'][:10], '%Y-%m-%d')
                    patient_info['age'] = (datetime.now() - dob).days // 365
            
            # Mode 2: Avec patient_data direct
            elif patient_data:
                logger.info("📋 Utilisation des données directes")
                patient_info = patient_data
                medical_history = patient_data.get('medical_history', {})
            
            else:
                raise ValueError("patient_id ou patient_data requis")
            
            # Préparer les features
            logger.info("⚙️ Préparation des features")
            features = cls._feature_engineer.prepare_patient_features(
                patient_info, medical_history, consultation_data
            )
            
            # Prédiction
            logger.info("🧠 Prédiction en cours")
            prediction_result = cls._model_manager.predict(features)
            
            processing_time = int((time.time() - start_time) * 1000)
            
            response = {
                "success": True,
                "patient_id": patient_id or "manual",
                "predictions": prediction_result["predictions"],
                "total_medications": prediction_result["total_predicted"],
                "model_version": prediction_result["model_version"],
                "processing_time": f"{processing_time}ms",
                "timestamp": int(time.time()),
                "mock_mode": prediction_result.get("mock_mode", False)
            }
            
            logger.info(f"✅ Prédiction réussie: {len(prediction_result['predictions'])} médicaments")
            return response
            
        except Exception as e:
            logger.error(f"❌ Erreur prédiction: {e}")
            return {
                "success": False,
                "error": str(e),
                "patient_id": patient_id or "manual",
                "processing_time": f"{int((time.time() - start_time) * 1000)}ms"
            }
    
    @classmethod
    def is_model_loaded(cls) -> bool:
        return cls._initialized and cls._model_manager and cls._model_manager.is_loaded()