"""
MindLogic Python Bridge
=======================
Connects CSV/Excel mental health datasets to the Prolog reasoning engine.
Enables batch processing, result aggregation, and visualization.

Installation:
    pip install pyswip pandas matplotlib seaborn

Usage:
    python mindlogic_bridge.py --input mental_health_data.csv --output results.json
"""

import pandas as pd
import json
import sys
from pathlib import Path
from typing import Dict, List, Any, Optional
import warnings
warnings.filterwarnings('ignore')

try:
    from pyswip import Prolog
    PYSWIP_AVAILABLE = True
except ImportError:
    PYSWIP_AVAILABLE = False
    print("Warning: pyswip not installed. Running in simulation mode.")
    print("Install with: pip install pyswip")


class MindLogicBridge:
    """
    Bridge between Python data processing and Prolog reasoning engine.
    Handles data transformation, query execution, and result interpretation.
    """
    
    def __init__(self, prolog_file: str = "mindlogic.pl"):
        """
        Initialize the bridge and load Prolog knowledge base.
        
        Args:
            prolog_file: Path to the MindLogic Prolog file
        """
        self.prolog_file = prolog_file
        self.prolog = None
        
        if PYSWIP_AVAILABLE:
            try:
                self.prolog = Prolog()
                self.prolog.consult(prolog_file)
                print(f"✓ Prolog knowledge base loaded: {prolog_file}")
            except Exception as e:
                print(f"✗ Error loading Prolog file: {e}")
                self.prolog = None
        
        # Symptom mapping: CSV columns to Prolog symptom names
        self.symptom_mapping = {
            'stress_level': 'stress_level',
            'sleep_quality': 'sleep_quality',
            'sleep_hours': 'sleep_hours',
            'mood_swings': 'mood_swings',
            'motivation': 'motivation',
            'work_interest': 'work_interest',
            'social_interaction': 'social_interaction',
            'coping_difficulty': 'coping_difficulty',
            'anxiety_symptoms': 'panic_symptoms',
            'exercise_frequency': 'exercise_frequency',
            'concentration': 'concentration_difficulty',
            'energy_level': 'energy_level',
            'irritability': 'irritability',
            'negative_thoughts': 'negative_thoughts',
            'worry': 'worry_frequency',
            'social_withdrawal': 'isolation_preference',
            'self_care': 'self_care',
            'tension': 'tension',
            'overwhelm': 'overwhelm'
        }
    
    def load_csv(self, filepath: str) -> pd.DataFrame:
        """
        Load mental health dataset from CSV file.
        
        Expected columns: user_id, symptom_1, symptom_2, ..., symptom_n
        Values can be: numeric (0.0-1.0), linguistic (low/medium/high), or mixed
        
        Args:
            filepath: Path to CSV file
            
        Returns:
            DataFrame with mental health data
        """
        try:
            df = pd.read_csv(filepath)
            print(f"✓ Loaded dataset: {len(df)} users, {len(df.columns)} columns")
            return df
        except Exception as e:
            print(f"✗ Error loading CSV: {e}")
            return None
    
    def normalize_value(self, value: Any) -> str:
        """
        Convert various input formats to Prolog-compatible values.
        
        Args:
            value: Raw value from dataset (numeric, string, etc.)
            
        Returns:
            Prolog-compatible value representation
        """
        if pd.isna(value):
            return "0.0"
        
        # If numeric, ensure it's in [0, 1] range
        if isinstance(value, (int, float)):
            if value > 1.0:
                # Assume 0-10 scale, normalize to 0-1
                value = value / 10.0
            return str(round(float(value), 2))
        
        # If string, convert to lowercase for fuzzy matching
        value_str = str(value).lower().strip()
        
        # Map common linguistic terms
        term_mapping = {
            'none': 'none', 'no': 'none', '0': 'none',
            'minimal': 'minimal', 'very low': 'minimal',
            'low': 'low', 'slight': 'low',
            'mild': 'mild', 'moderate': 'moderate', 'medium': 'medium',
            'high': 'high', 'strong': 'high',
            'severe': 'severe', 'very high': 'severe',
            'extreme': 'extreme', 'critical': 'extreme',
            'good': 'good', 'excellent': 'good',
            'fair': 'fair', 'average': 'fair',
            'poor': 'poor', 'bad': 'poor',
            'very_poor': 'very_poor', 'very poor': 'very_poor'
        }
        
        return term_mapping.get(value_str, value_str)
    
    def user_to_prolog_facts(self, user_id: str, user_data: Dict[str, Any]) -> List[str]:
        """
        Convert a user's data row into Prolog fact assertions.
        
        Args:
            user_id: Unique user identifier
            user_data: Dictionary of symptom names to values
            
        Returns:
            List of Prolog assertion strings
        """
        facts = []
        
        for csv_col, prolog_symptom in self.symptom_mapping.items():
            if csv_col in user_data:
                value = self.normalize_value(user_data[csv_col])
                # Generate Prolog assertion
                fact = f"assertz(user_symptom('{user_id}', {prolog_symptom}, {value}))"
                facts.append(fact)
        
        return facts
    
    def query_mental_state(self, user_id: str) -> List[Dict[str, Any]]:
        """
        Query Prolog for all mental health conditions detected for a user.
        
        Args:
            user_id: User identifier
            
        Returns:
            List of detected conditions with confidence scores
        """
        if not self.prolog:
            return self._simulate_query(user_id)
        
        try:
            query = f"mental_state('{user_id}', Condition, Confidence, Evidence)"
            results = []
            
            for solution in self.prolog.query(query):
                results.append({
                    'condition': solution['Condition'],
                    'confidence': float(solution['Confidence']),
                    'evidence': str(solution['Evidence'])
                })
            
            return results
        except Exception as e:
            print(f"✗ Query error for {user_id}: {e}")
            return []
    
    def query_recommendations(self, user_id: str) -> List[Dict[str, Any]]:
        """
        Query Prolog for personalized recommendations for a user.
        
        Args:
            user_id: User identifier
            
        Returns:
            List of recommendations with urgency levels
        """
        if not self.prolog:
            return []
        
        try:
            query = f"recommendation('{user_id}', Condition, Urgency, Interventions)"
            results = []
            
            for solution in self.prolog.query(query):
                results.append({
                    'condition': solution['Condition'],
                    'urgency': solution['Urgency'],
                    'interventions': solution['Interventions']
                })
            
            return results
        except Exception as e:
            print(f"✗ Recommendation query error for {user_id}: {e}")
            return []
    
    def _simulate_query(self, user_id: str) -> List[Dict[str, Any]]:
        """Simulate query results when Prolog is not available."""
        return [{
            'condition': 'depression',
            'confidence': 0.65,
            'evidence': '[simulated_evidence]'
        }]
    
    def process_user(self, user_id: str, user_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Complete pipeline: load user data → query reasoning → get recommendations.
        
        Args:
            user_id: User identifier
            user_data: User's symptom data
            
        Returns:
            Complete analysis result dictionary
        """
        # Generate and assert facts
        facts = self.user_to_prolog_facts(user_id, user_data)
        
        if self.prolog:
            # Clear existing data for this user
            try:
                self.prolog.query(f"clear_user_data('{user_id}')")
            except:
                pass
            
            # Assert new facts
            for fact in facts:
                try:
                    list(self.prolog.query(fact))
                except Exception as e:
                    print(f"Warning: Could not assert fact: {fact}")
        
        # Query for mental states
        conditions = self.query_mental_state(user_id)
        
        # Query for recommendations
        recommendations = self.query_recommendations(user_id)
        
        return {
            'user_id': user_id,
            'symptoms_loaded': len(facts),
            'conditions': conditions,
            'recommendations': recommendations
        }
    
    def batch_process(self, df: pd.DataFrame, user_id_col: str = 'user_id') -> List[Dict[str, Any]]:
        """
        Process entire dataset and generate results for all users.
        
        Args:
            df: DataFrame with user mental health data
            user_id_col: Name of column containing user IDs
            
        Returns:
            List of analysis results for all users
        """
        results = []
        
        print(f"\nProcessing {len(df)} users...")
        for idx, row in df.iterrows():
            user_id = str(row[user_id_col]) if user_id_col in row else f"user_{idx}"
            user_data = row.to_dict()
            
            result = self.process_user(user_id, user_data)
            results.append(result)
            
            if (idx + 1) % 10 == 0:
                print(f"  Processed: {idx + 1}/{len(df)}")
        
        print(f"✓ Batch processing complete: {len(results)} users analyzed")
        return results
    
    def generate_summary_statistics(self, results: List[Dict[str, Any]]) -> Dict[str, Any]:
        """
        Aggregate statistics across all analyzed users.
        
        Args:
            results: List of individual user analysis results
            
        Returns:
            Summary statistics dictionary
        """
        condition_counts = {}
        total_users = len(results)
        users_with_conditions = 0
        
        for result in results:
            if result['conditions']:
                users_with_conditions += 1
                for condition in result['conditions']:
                    cond_name = condition['condition']
                    if cond_name not in condition_counts:
                        condition_counts[cond_name] = {
                            'count': 0,
                            'total_confidence': 0.0,
                            'confidences': []
                        }
                    condition_counts[cond_name]['count'] += 1
                    condition_counts[cond_name]['total_confidence'] += condition['confidence']
                    condition_counts[cond_name]['confidences'].append(condition['confidence'])
        
        # Calculate averages
        summary = {
            'total_users': total_users,
            'users_with_conditions': users_with_conditions,
            'percentage_affected': (users_with_conditions / total_users * 100) if total_users > 0 else 0,
            'conditions': {}
        }
        
        for cond_name, stats in condition_counts.items():
            summary['conditions'][cond_name] = {
                'count': stats['count'],
                'percentage': (stats['count'] / total_users * 100),
                'avg_confidence': (stats['total_confidence'] / stats['count']),
                'min_confidence': min(stats['confidences']),
                'max_confidence': max(stats['confidences'])
            }
        
        return summary
    
    def export_results(self, results: List[Dict[str, Any]], output_file: str):
        """
        Export analysis results to JSON file.
        
        Args:
            results: Analysis results
            output_file: Output file path
        """
        summary = self.generate_summary_statistics(results)
        
        output = {
            'summary': summary,
            'detailed_results': results,
            'metadata': {
                'total_users_analyzed': len(results),
                'prolog_engine': 'active' if self.prolog else 'simulated'
            }
        }
        
        with open(output_file, 'w') as f:
            json.dump(output, f, indent=2)
        
        print(f"✓ Results exported to: {output_file}")


def create_sample_dataset(n_users: int = 50, output_file: str = "sample_mental_health_data.csv"):
    """
    Generate a synthetic mental health dataset for testing.
    
    Args:
        n_users: Number of users to generate
        output_file: Output CSV file path
    """
    import numpy as np
    
    np.random.seed(42)
    
    # Define user archetypes with different symptom patterns
    archetypes = {
        'healthy': {
            'stress_level': (0.1, 0.3),
            'sleep_hours': (7, 9),
            'mood_swings': (0.0, 0.3),
            'motivation': (0.7, 1.0),
            'work_interest': (0.7, 1.0),
            'social_interaction': (0.6, 1.0),
            'anxiety_symptoms': (0.0, 0.2),
            'exercise_frequency': (0.5, 1.0)
        },
        'depression': {
            'stress_level': (0.4, 0.7),
            'sleep_hours': (4, 6),
            'mood_swings': (0.4, 0.7),
            'motivation': (0.0, 0.3),
            'work_interest': (0.0, 0.3),
            'social_interaction': (0.0, 0.3),
            'anxiety_symptoms': (0.2, 0.5),
            'exercise_frequency': (0.0, 0.2)
        },
        'anxiety': {
            'stress_level': (0.7, 1.0),
            'sleep_hours': (4, 6),
            'mood_swings': (0.3, 0.6),
            'motivation': (0.4, 0.7),
            'work_interest': (0.4, 0.7),
            'social_interaction': (0.3, 0.6),
            'anxiety_symptoms': (0.7, 1.0),
            'exercise_frequency': (0.2, 0.5)
        },
        'burnout': {
            'stress_level': (0.8, 1.0),
            'sleep_hours': (4, 6),
            'mood_swings': (0.5, 0.8),
            'motivation': (0.0, 0.2),
            'work_interest': (0.0, 0.2),
            'social_interaction': (0.2, 0.5),
            'anxiety_symptoms': (0.4, 0.7),
            'exercise_frequency': (0.0, 0.1)
        }
    }
    
    # Distribution of archetypes
    archetype_distribution = {
        'healthy': 0.4,
        'depression': 0.25,
        'anxiety': 0.2,
        'burnout': 0.15
    }
    
    users = []
    for i in range(n_users):
        # Select archetype
        archetype_choice = np.random.choice(
            list(archetype_distribution.keys()),
            p=list(archetype_distribution.values())
        )
        
        archetype = archetypes[archetype_choice]
        
        # Generate user data with noise
        user = {'user_id': f'user_{i+1:03d}'}
        for symptom, (min_val, max_val) in archetype.items():
            # Add random variation
            value = np.random.uniform(min_val, max_val)
            # Add noise
            noise = np.random.normal(0, 0.05)
            value = np.clip(value + noise, 0, 1)
            
            if symptom == 'sleep_hours':
                user[symptom] = round(value, 1)
            else:
                user[symptom] = round(value, 2)
        
        users.append(user)
    
    df = pd.DataFrame(users)
    df.to_csv(output_file, index=False)
    print(f"✓ Sample dataset created: {output_file} ({n_users} users)")
    return df


def main():
    """
    Main execution function with command-line interface.
    """
    import argparse
    
    parser = argparse.ArgumentParser(description='MindLogic Python-Prolog Bridge')
    parser.add_argument('--input', type=str, help='Input CSV file')
    parser.add_argument('--output', type=str, default='mindlogic_results.json',
                       help='Output JSON file')
    parser.add_argument('--prolog', type=str, default='mindlogic.pl',
                       help='Prolog knowledge base file')
    parser.add_argument('--generate-sample', action='store_true',
                       help='Generate sample dataset')
    parser.add_argument('--n-users', type=int, default=50,
                       help='Number of users in sample dataset')
    
    args = parser.parse_args()
    
    # Generate sample dataset if requested
    if args.generate_sample:
        df = create_sample_dataset(args.n_users)
        if not args.input:
            args.input = "sample_mental_health_data.csv"
    
    # Validate input
    if not args.input:
        print("Error: Please provide --input CSV file or use --generate-sample")
        return
    
    # Initialize bridge
    print("\n╔════════════════════════════════════════════════════════════╗")
    print("║          MindLogic Python-Prolog Bridge v1.0              ║")
    print("╚════════════════════════════════════════════════════════════╝\n")
    
    bridge = MindLogicBridge(args.prolog)
    
    # Load dataset
    df = bridge.load_csv(args.input)
    if df is None:
        return
    
    # Process all users
    results = bridge.batch_process(df)
    
    # Generate and print summary
    summary = bridge.generate_summary_statistics(results)
    print("\n" + "="*60)
    print("SUMMARY STATISTICS")
    print("="*60)
    print(f"Total users analyzed: {summary['total_users']}")
    print(f"Users with conditions: {summary['users_with_conditions']} "
          f"({summary['percentage_affected']:.1f}%)")
    print(f"\nCondition breakdown:")
    for condition, stats in summary['conditions'].items():
        print(f"  • {condition}: {stats['count']} users ({stats['percentage']:.1f}%), "
              f"avg confidence: {stats['avg_confidence']:.2%}")
    print("="*60 + "\n")
    
    # Export results
    bridge.export_results(results, args.output)
    
    print("\n✓ Analysis complete!")
    print(f"  Results saved to: {args.output}")
    print(f"  View detailed results: cat {args.output} | python -m json.tool")


if __name__ == "__main__":
    main()


"""
EXAMPLE USAGE:
==============

1. Generate and analyze sample data:
   python mindlogic_bridge.py --generate-sample --n-users 100

2. Analyze existing CSV:
   python mindlogic_bridge.py --input my_data.csv --output results.json

3. Python API usage:
   
   from mindlogic_bridge import MindLogicBridge
   
   bridge = MindLogicBridge("mindlogic.pl")
   df = bridge.load_csv("mental_health_data.csv")
   results = bridge.batch_process(df)
   bridge.export_results(results, "output.json")

4. Single user analysis:
   
   user_data = {
       'stress_level': 0.75,
       'sleep_hours': 5,
       'mood_swings': 0.6,
       'motivation': 0.2,
       'work_interest': 0.1
   }
   result = bridge.process_user("user_001", user_data)
   print(result['conditions'])
"""