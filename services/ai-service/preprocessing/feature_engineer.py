import pandas as pd
import numpy as np
from typing import Dict, Any, List
import logging
from datetime import datetime

logger = logging.getLogger(__name__)

class FeatureEngineer:
    def __init__(self):
        pass
    
    def prepare_patient_features(self, patient_data: Dict[str, Any], 
                               medical_history: Dict[str, Any],
                               consultation_data: Dict[str, Any] = None) -> List[float]:
        try:
            features = {}
            
            logger.info("⚙️ Début préparation des features")
            
            # 1. FEATURES DÉMOGRAPHIQUES
            features['age'] = patient_data.get('age', 45)
            if 'dob' in patient_data and 'age' not in patient_data:
                try:
                    dob = datetime.strptime(patient_data['dob'][:10], '%Y-%m-%d')
                    features['age'] = (datetime.now() - dob).days // 365
                except:
                    features['age'] = 45
            
            gender = patient_data.get('gender', '').lower()
            features['gender_female'] = 1 if gender == 'female' else 0
            features['gender_male'] = 1 if gender == 'male' else 0
            features['gender_other'] = 1 if gender == 'other' else 0
            
            logger.info(f"📊 Age: {features['age']}, Genre: {gender}")
            
            # 2. FEATURES MÉDICALES avec valeurs par défaut réalistes
            features['bloodGlucoseLevel'] = medical_history.get('bloodGlucoseLevel', 145)  # Valeur élevée par défaut
            features['heartRate'] = medical_history.get('heartRate', 85)  # Valeur élevée
            features['oxygenSaturation'] = medical_history.get('oxygenSaturation', 96)  # Légèrement bas
            features['respiratoryRate'] = medical_history.get('respiratoryRate', 18)  # Élevé
            features['bodyTemperature'] = medical_history.get('bodyTemperature', 37.2)  # Légère fièvre
            features['weight'] = medical_history.get('weight', 82)  # Surpoids léger
            features['height'] = medical_history.get('height', 175)
            
            logger.info(f"🩺 Glucose: {features['bloodGlucoseLevel']}, Rythme cardiaque: {features['heartRate']}")
            
            # 3. FEATURES DÉRIVÉES
            height_m = features['height'] / 100
            features['BMI'] = features['weight'] / (height_m ** 2) if height_m > 0 else 25
            
            # Pression artérielle avec valeurs par défaut élevées
            bp = medical_history.get('bloodPressure', '150/95')  # Hypertension par défaut
            if isinstance(bp, str) and '/' in bp:
                try:
                    systolic, diastolic = bp.split('/')
                    features['systolicBP'] = float(systolic)
                    features['diastolicBP'] = float(diastolic)
                except:
                    features['systolicBP'] = 150  # Hypertension
                    features['diastolicBP'] = 95
            else:
                features['systolicBP'] = 150
                features['diastolicBP'] = 95
            
            logger.info(f"🩸 Tension: {features['systolicBP']}/{features['diastolicBP']}, BMI: {features['BMI']:.1f}")
            
            # 4. GROUPES D'ÂGE
            age = features['age']
            features['ageGroup_Child'] = 1 if age <= 18 else 0
            features['ageGroup_YoungAdult'] = 1 if 18 < age <= 40 else 0
            features['ageGroup_Adult'] = 1 if 40 < age <= 60 else 0
            features['ageGroup_Senior'] = 1 if 60 < age <= 80 else 0
            features['ageGroup_Elderly'] = 1 if age > 80 else 0
            
            # 5. HABITUDES DE VIE
            smoking = medical_history.get('smokingStatus', 'Ex-smoker').lower()
            features['smokingStatus_ex-smoker'] = 1 if 'ex' in smoking else 0
            features['smokingStatus_non-smoker'] = 1 if 'non' in smoking else 0
            features['smokingStatus_smoker'] = 1 if 'smoker' in smoking and 'non' not in smoking and 'ex' not in smoking else 0
            
            alcohol = medical_history.get('alcoholConsumption', 'Occasionally').lower()
            features['alcoholConsumption_never'] = 1 if 'never' in alcohol else 0
            features['alcoholConsumption_occasionally'] = 1 if 'occasionally' in alcohol else 0
            features['alcoholConsumption_regularly'] = 1 if 'regularly' in alcohol else 0
            
            # 6. NORMALISATION DES FEATURES NUMÉRIQUES
            numeric_features = [
                'age', 'bloodGlucoseLevel', 'heartRate', 'oxygenSaturation',
                'respiratoryRate', 'bodyTemperature', 'weight', 'height', 
                'BMI', 'systolicBP', 'diastolicBP'
            ]
            
            logger.info("🔧 Normalisation des features...")
            for feature in numeric_features:
                if feature in features:
                    original_value = features[feature]
                    features[feature] = self._normalize_feature(feature, features[feature])
                    logger.debug(f"   {feature}: {original_value} → {features[feature]:.3f}")
            
            # Créer le vecteur final (331 dimensions)
            feature_vector = self._create_feature_vector(features)
            
            logger.info(f"✅ Features préparées: {len(feature_vector)} dimensions")
            logger.info(f"🎯 Premières features: {feature_vector[:5]}")
            
            return feature_vector
            
        except Exception as e:
            logger.error(f"❌ Erreur préparation features: {e}")
            raise
    
    def _normalize_feature(self, feature_name: str, value: float) -> float:
        # Statistiques du dataset d'entraînement
        normalization_stats = {
            'age': {'mean': 45, 'std': 15},
            'bloodGlucoseLevel': {'mean': 100, 'std': 30},
            'heartRate': {'mean': 75, 'std': 15},
            'oxygenSaturation': {'mean': 97, 'std': 3},
            'respiratoryRate': {'mean': 16, 'std': 4},
            'bodyTemperature': {'mean': 37, 'std': 1},
            'weight': {'mean': 70, 'std': 15},
            'height': {'mean': 170, 'std': 10},
            'BMI': {'mean': 25, 'std': 5},
            'systolicBP': {'mean': 125, 'std': 20},
            'diastolicBP': {'mean': 80, 'std': 10}
        }
        
        if feature_name in normalization_stats:
            stats = normalization_stats[feature_name]
            return (value - stats['mean']) / stats['std']
        
        return value
    
    def _create_feature_vector(self, features: Dict[str, float]) -> List[float]:
        # Features de base
        expected_features = [
            'age', 'bloodGlucoseLevel', 'heartRate', 'oxygenSaturation',
            'respiratoryRate', 'bodyTemperature', 'weight', 'height', 'BMI',
            'systolicBP', 'diastolicBP',
            'gender_female', 'gender_male', 'gender_other',
            'smokingStatus_ex-smoker', 'smokingStatus_non-smoker', 'smokingStatus_smoker',
            'alcoholConsumption_never', 'alcoholConsumption_occasionally', 'alcoholConsumption_regularly',
            'ageGroup_Child', 'ageGroup_YoungAdult', 'ageGroup_Adult', 'ageGroup_Senior', 'ageGroup_Elderly'
        ]
        
        feature_vector = []
        for feature_name in expected_features:
            feature_vector.append(features.get(feature_name, 0.0))
        
        # Ajouter des zéros pour atteindre 331 features
        while len(feature_vector) < 331:
            feature_vector.append(0.0)
        
        return feature_vector[:331]  # S'assurer qu'on ne dépasse pas