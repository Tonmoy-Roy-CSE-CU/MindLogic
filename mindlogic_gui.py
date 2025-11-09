"""
MindLogic Interactive GUI
==========================
Graphical user interface for manual symptom input and assessment.

Installation:
    pip install tkinter pyswip

Usage:
    python mindlogic_gui.py
"""

import tkinter as tk
from tkinter import ttk, messagebox, scrolledtext
import json
from datetime import datetime
from pathlib import Path

try:
    from pyswip import Prolog
    PYSWIP_AVAILABLE = True
except ImportError:
    PYSWIP_AVAILABLE = False


class MindLogicGUI:
    """
    Interactive GUI for MindLogic Mental Health Assessment
    """
    
    def __init__(self, root, prolog_file="mindlogic.pl"):
        self.root = root
        self.root.title("MindLogic - Mental Health Assessment")
        self.root.geometry("900x700")
        
        # Initialize Prolog engine
        self.prolog = None
        if PYSWIP_AVAILABLE:
            try:
                self.prolog = Prolog()
                self.prolog.consult(prolog_file)
            except Exception as e:
                messagebox.showwarning("Warning", 
                    f"Could not load Prolog: {e}\nRunning in demo mode.")
        
        # User data
        self.user_id = None
        self.symptoms = {}
        self.current_section = 0
        
        # Symptom questions organized by section
        self.sections = [
            {
                'name': 'Stress & Emotional Well-being',
                'symptoms': [
                    ('stress_level', 'Current stress level:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe', 'Extreme']),
                    ('mood_swings', 'Frequency of mood swings:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe']),
                    ('irritability', 'Level of irritability:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe']),
                    ('tension', 'Physical tension:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe']),
                ]
            },
            {
                'name': 'Sleep Patterns',
                'symptoms': [
                    ('sleep_quality', 'Sleep quality:', 
                     ['Very Poor', 'Poor', 'Fair', 'Good', 'Excellent']),
                    ('sleep_hours', 'Average sleep hours per night:', 'numeric'),
                ]
            },
            {
                'name': 'Motivation & Energy',
                'symptoms': [
                    ('motivation', 'Motivation level:', 
                     ['None', 'Minimal', 'Low', 'Moderate', 'High', 'Very High']),
                    ('energy_level', 'Energy level:', 
                     ['None', 'Minimal', 'Low', 'Moderate', 'High', 'Very High']),
                    ('work_interest', 'Interest in work/activities:', 
                     ['None', 'Minimal', 'Low', 'Moderate', 'High', 'Very High']),
                ]
            },
            {
                'name': 'Social Interaction',
                'symptoms': [
                    ('social_interaction', 'Level of social interaction:', 
                     ['None', 'Minimal', 'Low', 'Moderate', 'High', 'Very High']),
                    ('isolation_preference', 'Preference for isolation:', 
                     ['None', 'Minimal', 'Low', 'Moderate', 'High', 'Very High']),
                ]
            },
            {
                'name': 'Thinking & Concentration',
                'symptoms': [
                    ('concentration_difficulty', 'Difficulty concentrating:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe']),
                    ('negative_thoughts', 'Frequency of negative thoughts:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe', 'Extreme']),
                    ('worry_frequency', 'How often you worry:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe', 'Extreme']),
                ]
            },
            {
                'name': 'Anxiety & Panic',
                'symptoms': [
                    ('panic_symptoms', 'Panic/anxiety attacks:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe']),
                ]
            },
            {
                'name': 'Coping & Self-Care',
                'symptoms': [
                    ('coping_difficulty', 'Difficulty coping with stress:', 
                     ['None', 'Minimal', 'Mild', 'Moderate', 'High', 'Severe', 'Extreme']),
                    ('exercise_frequency', 'Exercise times per week:', 'numeric'),
                    ('self_care', 'Self-care habits:', 
                     ['Very Poor', 'Poor', 'Fair', 'Good', 'Excellent']),
                ]
            }
        ]
        
        self.create_ui()
    
    def create_ui(self):
        """Create the main user interface"""
        # Header
        header_frame = tk.Frame(self.root, bg='#2c3e50', height=80)
        header_frame.pack(fill=tk.X)
        
        title = tk.Label(header_frame, text="MindLogic", 
                        font=('Arial', 24, 'bold'), 
                        bg='#2c3e50', fg='white')
        title.pack(pady=10)
        
        subtitle = tk.Label(header_frame, 
                           text="Cognitive Reasoning for Mental Health Support",
                           font=('Arial', 11), bg='#2c3e50', fg='#ecf0f1')
        subtitle.pack()
        
        # Main container
        self.main_container = tk.Frame(self.root)
        self.main_container.pack(fill=tk.BOTH, expand=True, padx=20, pady=20)
        
        # Show welcome screen
        self.show_welcome()
    
    def show_welcome(self):
        """Display welcome screen"""
        self.clear_container()
        
        welcome_frame = tk.Frame(self.main_container)
        welcome_frame.pack(expand=True)
        
        tk.Label(welcome_frame, 
                text="Welcome to MindLogic Assessment",
                font=('Arial', 18, 'bold')).pack(pady=20)
        
        tk.Label(welcome_frame,
                text="This assessment will help evaluate your mental well-being\n"
                     "through a series of questions about your symptoms and feelings.\n\n"
                     "Your responses will be analyzed using AI reasoning\n"
                     "to provide personalized insights and recommendations.",
                font=('Arial', 11),
                justify=tk.CENTER).pack(pady=10)
        
        tk.Label(welcome_frame,
                text="Please enter your name or ID:",
                font=('Arial', 12)).pack(pady=(30, 10))
        
        self.user_id_entry = tk.Entry(welcome_frame, font=('Arial', 12), width=30)
        self.user_id_entry.pack(pady=10)
        self.user_id_entry.focus()
        
        button_frame = tk.Frame(welcome_frame)
        button_frame.pack(pady=20)
        
        tk.Button(button_frame, text="Start Full Assessment",
                 command=lambda: self.start_assessment('full'),
                 bg='#3498db', fg='white', font=('Arial', 12, 'bold'),
                 padx=20, pady=10).pack(side=tk.LEFT, padx=5)
        
        tk.Button(button_frame, text="Quick Assessment (8 Questions)",
                 command=lambda: self.start_assessment('quick'),
                 bg='#2ecc71', fg='white', font=('Arial', 12, 'bold'),
                 padx=20, pady=10).pack(side=tk.LEFT, padx=5)
        
        # Disclaimer
        tk.Label(welcome_frame,
                text="⚠️ This tool is for informational purposes only.\n"
                     "It does not replace professional mental health care.",
                font=('Arial', 9, 'italic'),
                fg='#7f8c8d').pack(pady=(30, 0))
    
    def start_assessment(self, mode):
        """Start the assessment process"""
        user_id = self.user_id_entry.get().strip()
        if not user_id:
            messagebox.showwarning("Input Required", "Please enter your name or ID")
            return
        
        self.user_id = user_id
        self.symptoms = {}
        self.current_section = 0
        
        if mode == 'quick':
            # Quick mode: only essential questions
            self.sections = [
                {
                    'name': 'Quick Assessment',
                    'symptoms': [
                        ('stress_level', 'Current stress level:', 
                         ['Low', 'Moderate', 'High', 'Extreme']),
                        ('sleep_hours', 'Average sleep hours:', 'numeric'),
                        ('mood_swings', 'Mood changes:', 
                         ['Minimal', 'Moderate', 'High', 'Severe']),
                        ('motivation', 'Motivation:', 
                         ['Minimal', 'Low', 'Moderate', 'High']),
                        ('work_interest', 'Work interest:', 
                         ['Minimal', 'Low', 'Moderate', 'High']),
                        ('social_interaction', 'Social interaction:', 
                         ['Minimal', 'Low', 'Moderate', 'High']),
                        ('worry_frequency', 'Worry frequency:', 
                         ['Minimal', 'Moderate', 'High', 'Extreme']),
                        ('coping_difficulty', 'Coping difficulty:', 
                         ['Minimal', 'Moderate', 'High', 'Extreme']),
                    ]
                }
            ]
        
        self.show_section()
    
    def show_section(self):
        """Display current section of questions"""
        if self.current_section >= len(self.sections):
            self.show_results()
            return
        
        self.clear_container()
        
        section = self.sections[self.current_section]
        
        # Progress bar
        progress = (self.current_section / len(self.sections)) * 100
        progress_frame = tk.Frame(self.main_container)
        progress_frame.pack(fill=tk.X, pady=(0, 20))
        
        tk.Label(progress_frame, 
                text=f"Section {self.current_section + 1} of {len(self.sections)}",
                font=('Arial', 10)).pack(anchor=tk.W)
        
        progress_bar = ttk.Progressbar(progress_frame, length=400, 
                                       mode='determinate', value=progress)
        progress_bar.pack(fill=tk.X, pady=5)
        
        # Section title
        tk.Label(self.main_container,
                text=section['name'],
                font=('Arial', 16, 'bold'),
                fg='#2c3e50').pack(pady=(0, 20))
        
        # Questions frame with scrollbar
        canvas = tk.Canvas(self.main_container)
        scrollbar = tk.Scrollbar(self.main_container, orient="vertical", 
                                command=canvas.yview)
        scrollable_frame = tk.Frame(canvas)
        
        scrollable_frame.bind(
            "<Configure>",
            lambda e: canvas.configure(scrollregion=canvas.bbox("all"))
        )
        
        canvas.create_window((0, 0), window=scrollable_frame, anchor="nw")
        canvas.configure(yscrollcommand=scrollbar.set)
        
        # Add questions
        self.input_widgets = []
        for symptom, question, options in section['symptoms']:
            self.add_question(scrollable_frame, symptom, question, options)
        
        canvas.pack(side="left", fill="both", expand=True)
        scrollbar.pack(side="right", fill="y")
        
        # Navigation buttons
        nav_frame = tk.Frame(self.main_container)
        nav_frame.pack(pady=20)
        
        if self.current_section > 0:
            tk.Button(nav_frame, text="← Previous",
                     command=self.previous_section,
                     font=('Arial', 11),
                     padx=20, pady=5).pack(side=tk.LEFT, padx=5)
        
        next_text = "Next →" if self.current_section < len(self.sections) - 1 else "Generate Report"
        tk.Button(nav_frame, text=next_text,
                 command=self.next_section,
                 bg='#3498db', fg='white',
                 font=('Arial', 11, 'bold'),
                 padx=20, pady=5).pack(side=tk.LEFT, padx=5)
    
    def add_question(self, parent, symptom, question, options):
        """Add a question widget to the form"""
        q_frame = tk.Frame(parent, pady=10)
        q_frame.pack(fill=tk.X, padx=20, pady=10)
        
        tk.Label(q_frame, text=question, 
                font=('Arial', 11, 'bold')).pack(anchor=tk.W)
        
        if options == 'numeric':
            # Numeric input
            var = tk.StringVar()
            spinbox = tk.Spinbox(q_frame, from_=0, to=24, 
                                textvariable=var, font=('Arial', 11),
                                width=10)
            spinbox.pack(anchor=tk.W, pady=5)
            self.input_widgets.append((symptom, var, 'numeric'))
        else:
            # Multiple choice
            var = tk.StringVar(value=options[len(options)//2])  # Default to middle option
            for option in options:
                rb = tk.Radiobutton(q_frame, text=option, variable=var,
                                   value=option.lower().replace(' ', '_'),
                                   font=('Arial', 10))
                rb.pack(anchor=tk.W, padx=20)
            self.input_widgets.append((symptom, var, 'choice'))
    
    def next_section(self):
        """Save current section and move to next"""
        # Validate and save current inputs
        for symptom, var, input_type in self.input_widgets:
            value = var.get()
            if input_type == 'numeric':
                try:
                    self.symptoms[symptom] = float(value)
                except ValueError:
                    messagebox.showwarning("Invalid Input", 
                        f"Please enter a valid number for {symptom}")
                    return
            else:
                self.symptoms[symptom] = value
        
        self.current_section += 1
        self.show_section()
    
    def previous_section(self):
        """Go back to previous section"""
        self.current_section -= 1
        self.show_section()
    
    def show_results(self):
        """Generate and display results"""
        self.clear_container()
        
        # Processing message
        tk.Label(self.main_container,
                text="Analyzing your responses...",
                font=('Arial', 16, 'bold')).pack(pady=50)
        
        self.root.update()
        
        # Process through Prolog
        results = self.process_symptoms()
        
        # Display results
        self.clear_container()
        
        # Results header
        header = tk.Frame(self.main_container, bg='#ecf0f1', pady=15)
        header.pack(fill=tk.X)
        
        tk.Label(header, text=f"Assessment Results for {self.user_id}",
                font=('Arial', 18, 'bold'), bg='#ecf0f1',
                fg='#2c3e50').pack()
        
        tk.Label(header, text=datetime.now().strftime("%Y-%m-%d %H:%M"),
                font=('Arial', 10), bg='#ecf0f1',
                fg='#7f8c8d').pack()
        
        # Results content with scrollbar
        results_frame = scrolledtext.ScrolledText(self.main_container,
                                                 wrap=tk.WORD,
                                                 font=('Arial', 11),
                                                 height=20)
        results_frame.pack(fill=tk.BOTH, expand=True, pady=20)
        
        # Format and display results
        self.format_results(results_frame, results)
        results_frame.config(state=tk.DISABLED)
        
        # Action buttons
        button_frame = tk.Frame(self.main_container)
        button_frame.pack(pady=10)
        
        tk.Button(button_frame, text="Save Report",
                 command=lambda: self.save_report(results),
                 bg='#2ecc71', fg='white',
                 font=('Arial', 11, 'bold'),
                 padx=20, pady=5).pack(side=tk.LEFT, padx=5)
        
        tk.Button(button_frame, text="New Assessment",
                 command=self.show_welcome,
                 bg='#3498db', fg='white',
                 font=('Arial', 11, 'bold'),
                 padx=20, pady=5).pack(side=tk.LEFT, padx=5)
        
        tk.Button(button_frame, text="Exit",
                 command=self.root.quit,
                 font=('Arial', 11),
                 padx=20, pady=5).pack(side=tk.LEFT, padx=5)
    
    def process_symptoms(self):
        """Send symptoms to Prolog and get results"""
        if not self.prolog:
            return self.simulate_results()
        
        # Clear previous data
        try:
            list(self.prolog.query(f"clear_user_data('{self.user_id}')"))
        except:
            pass
        
        # Assert symptoms
        for symptom, value in self.symptoms.items():
            try:
                query = f"assertz(user_symptom('{self.user_id}', {symptom}, {value}))"
                list(self.prolog.query(query))
            except Exception as e:
                print(f"Error asserting {symptom}: {e}")
        
        # Query for conditions
        conditions = []
        try:
            query = f"mental_state('{self.user_id}', Condition, Confidence, Evidence)"
            for solution in self.prolog.query(query):
                conditions.append({
                    'condition': solution['Condition'],
                    'confidence': float(solution['Confidence']),
                    'evidence': str(solution['Evidence'])
                })
        except Exception as e:
            print(f"Query error: {e}")
        
        # Query for recommendations
        recommendations = []
        try:
            query = f"recommendation('{self.user_id}', Condition, Urgency, Interventions)"
            for solution in self.prolog.query(query):
                recommendations.append({
                    'condition': solution['Condition'],
                    'urgency': solution['Urgency'],
                    'interventions': solution['Interventions']
                })
        except Exception as e:
            print(f"Recommendation query error: {e}")
        
        return {
            'conditions': conditions,
            'recommendations': recommendations,
            'symptoms': self.symptoms
        }
    
    def simulate_results(self):
        """Simulate results when Prolog is not available"""
        return {
            'conditions': [
                {'condition': 'mild_stress', 'confidence': 0.65, 
                 'evidence': '[simulated]'}
            ],
            'recommendations': [
                {'condition': 'mild_stress', 'urgency': 'low',
                 'interventions': ['Practice relaxation', 'Maintain sleep schedule']}
            ],
            'symptoms': self.symptoms
        }
    
    def format_results(self, text_widget, results):
        """Format and display results in text widget"""
        text_widget.insert(tk.END, "="*60 + "\n")
        text_widget.insert(tk.END, "MENTAL HEALTH ASSESSMENT RESULTS\n")
        text_widget.insert(tk.END, "="*60 + "\n\n")
        
        # Conditions
        text_widget.insert(tk.END, "DETECTED CONDITIONS:\n")
        text_widget.insert(tk.END, "-"*60 + "\n")
        
        if not results['conditions']:
            text_widget.insert(tk.END, "✓ No significant mental health conditions detected.\n")
            text_widget.insert(tk.END, "  Your responses indicate generally healthy mental well-being.\n\n")
        else:
            for cond in results['conditions']:
                confidence_pct = cond['confidence'] * 100
                text_widget.insert(tk.END, f"\n• {cond['condition'].upper()}\n")
                text_widget.insert(tk.END, f"  Confidence: {confidence_pct:.1f}%\n")
                
                # Severity indicator
                if confidence_pct >= 75:
                    text_widget.insert(tk.END, "  Severity: HIGH ⚠️\n")
                elif confidence_pct >= 60:
                    text_widget.insert(tk.END, "  Severity: MODERATE\n")
                else:
                    text_widget.insert(tk.END, "  Severity: MILD\n")
        
        # Recommendations
        text_widget.insert(tk.END, "\n" + "="*60 + "\n")
        text_widget.insert(tk.END, "PERSONALIZED RECOMMENDATIONS:\n")
        text_widget.insert(tk.END, "="*60 + "\n")
        
        if not results['recommendations']:
            text_widget.insert(tk.END, "\nContinue maintaining healthy habits:\n")
            text_widget.insert(tk.END, "• Regular sleep schedule\n")
            text_widget.insert(tk.END, "• Physical exercise\n")
            text_widget.insert(tk.END, "• Social connections\n")
            text_widget.insert(tk.END, "• Stress management\n")
        else:
            for rec in results['recommendations']:
                text_widget.insert(tk.END, f"\nFor {rec['condition']} ")
                text_widget.insert(tk.END, f"(Urgency: {rec['urgency']}):\n\n")
                
                interventions = rec['interventions']
                if isinstance(interventions, str):
                    interventions = [interventions]
                
                for i, intervention in enumerate(interventions, 1):
                    text_widget.insert(tk.END, f"  {i}. {intervention}\n")
        
        # Important disclaimer
        text_widget.insert(tk.END, "\n" + "="*60 + "\n")
        text_widget.insert(tk.END, "⚠️  IMPORTANT DISCLAIMER\n")
        text_widget.insert(tk.END, "="*60 + "\n")
        text_widget.insert(tk.END, 
            "\nThis assessment is a screening tool only and does not constitute\n"
            "a clinical diagnosis. If you're experiencing significant distress:\n\n"
            "• Consult a licensed mental health professional\n"
            "• Contact your doctor or therapist\n"
            "• In crisis: Call emergency services or crisis hotline\n"
            "  (US: 988 Suicide & Crisis Lifeline)\n")
    
    def save_report(self, results):
        """Save report to file"""
        filename = f"mindlogic_report_{self.user_id}_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        
        report = {
            'user_id': self.user_id,
            'timestamp': datetime.now().isoformat(),
            'symptoms': results['symptoms'],
            'conditions': results['conditions'],
            'recommendations': results['recommendations']
        }
        
        try:
            with open(filename, 'w') as f:
                json.dump(report, f, indent=2)
            messagebox.showinfo("Success", f"Report saved to {filename}")
        except Exception as e:
            messagebox.showerror("Error", f"Could not save report: {e}")
    
    def clear_container(self):
        """Clear all widgets from main container"""
        for widget in self.main_container.winfo_children():
            widget.destroy()


def main():
    """Launch the GUI application"""
    root = tk.Tk()
    app = MindLogicGUI(root)
    root.mainloop()


if __name__ == "__main__":
    main()