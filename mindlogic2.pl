/*******************************************************************************
 * MindLogic: Cognitive Reasoning Framework for Explainable Mental Health Support
 *
 * A symbolic AI system using multi-layered rule-based reasoning with backward
 * chaining, uncertainty handling, and explainable inference paths.
 *
 * Architecture:
 * Layer 1: Raw symptoms and behavioral indicators (user input)
 * Layer 2: Intermediate psychological states (inferred)
 * Layer 3: Mental health outcomes (diagnosed conditions)
 * Layer 4: Personalized recommendations and interventions
 *
 * Research Focus: Explainable AI for mental health, combining symbolic reasoning
 * with uncertainty quantification for transparent, interpretable diagnoses.
 ******************************************************************************/

:- dynamic user_symptom/3.        % user_symptom(User, Symptom, Value)
:- dynamic inference_trace/4.      % inference_trace(User, Conclusion, Evidence, Confidence)
:- dynamic explanation_path/3.     % explanation_path(User, Goal, Path)

/*******************************************************************************
 * LAYER 1: SYMPTOM ONTOLOGY AND FUZZY VALUE MAPPING
 *
 * Defines the fuzzy logic framework for handling partial truths and degrees
 * of symptom severity. Each symptom can have linguistic values mapped to
 * numerical confidence scores.
 ******************************************************************************/

% Fuzzy value mappings: linguistic terms to confidence scores [0.0-1.0]
fuzzy_value(none, 0.0).
fuzzy_value(minimal, 0.2).
fuzzy_value(low, 0.3).
fuzzy_value(mild, 0.4).
fuzzy_value(moderate, 0.5).
fuzzy_value(medium, 0.6).
fuzzy_value(high, 0.75).
fuzzy_value(severe, 0.9).
fuzzy_value(extreme, 1.0).

% Numerical range mapping for continuous variables
fuzzy_sleep_quality(Hours, Quality, Confidence) :-
    ( Hours >= 7, Hours =< 9 -> Quality = good, Confidence = 0.9
    ; Hours >= 6, Hours < 7 -> Quality = fair, Confidence = 0.6
    ; Hours >= 5, Hours < 6 -> Quality = poor, Confidence = 0.7
    ; Hours < 5 -> Quality = very_poor, Confidence = 0.9
    ; Hours > 9 -> Quality = excessive, Confidence = 0.6
    ).

fuzzy_exercise_level(Times_Per_Week, Level, Confidence) :-
    ( Times_Per_Week >= 4 -> Level = active, Confidence = 0.9
    ; Times_Per_Week >= 2 -> Level = moderate, Confidence = 0.7
    ; Times_Per_Week >= 1 -> Level = low, Confidence = 0.6
    ; Times_Per_Week = 0 -> Level = sedentary, Confidence = 0.9
    ).

/*******************************************************************************
 * LAYER 2: INTERMEDIATE PSYCHOLOGICAL STATE INFERENCE
 *
 * Rules that derive higher-level psychological constructs from raw symptoms.
 * These intermediate states form the bridge between observable behaviors
 * and clinical mental health conditions.
 ******************************************************************************/

% Emotional Dysregulation: difficulty managing emotional responses
intermediate_state(User, emotional_dysregulation, Confidence, Evidence) :-
    get_symptom_confidence(User, mood_swings, C1),
    get_symptom_confidence(User, irritability, C2),
    get_symptom_confidence(User, emotional_outbursts, C3),
    C1 >= 0.5, C2 >= 0.4,
    Confidence is (C1 + C2 + C3) / 3,
    Confidence >= 0.5,
    Evidence = [mood_swings(C1), irritability(C2), emotional_outbursts(C3)].

% Cognitive Impairment: difficulties with thinking, concentration, memory
intermediate_state(User, cognitive_impairment, Confidence, Evidence) :-
    get_symptom_confidence(User, concentration_difficulty, C1),
    get_symptom_confidence(User, memory_problems, C2),
    get_symptom_confidence(User, decision_making_difficulty, C3),
    C1 >= 0.5,
    Confidence is (C1 + C2 + C3) / 3,
    Confidence >= 0.45,
    Evidence = [concentration_difficulty(C1), memory_problems(C2),
                decision_making_difficulty(C3)].

% Social Withdrawal: reduced social interaction and engagement
intermediate_state(User, social_withdrawal, Confidence, Evidence) :-
    get_symptom_confidence(User, social_interaction, C1),
    get_symptom_confidence(User, isolation_preference, C2),
    get_symptom_confidence(User, communication_avoidance, C3),
    C1 =< 0.4,  % Low social interaction
    Confidence is (1.0 - C1 + C2 + C3) / 3,
    Confidence >= 0.5,
    Evidence = [low_social_interaction(C1), isolation_preference(C2),
                communication_avoidance(C3)].

% Anhedonia: loss of interest or pleasure in activities
intermediate_state(User, anhedonia, Confidence, Evidence) :-
    get_symptom_confidence(User, work_interest, C1),
    get_symptom_confidence(User, hobby_engagement, C2),
    get_symptom_confidence(User, pleasure_from_activities, C3),
    C1 =< 0.4, C2 =< 0.4,  % Low interest levels
    Confidence is (1.0 - C1 + 1.0 - C2 + 1.0 - C3) / 3,
    Confidence >= 0.5,
    Evidence = [low_work_interest(C1), low_hobby_engagement(C2),
                reduced_pleasure(C3)].

% Sleep Disturbance: disrupted sleep patterns
intermediate_state(User, sleep_disturbance, Confidence, Evidence) :-
    get_symptom_confidence(User, sleep_quality, C1),
    get_symptom_confidence(User, sleep_hours, Hours),
    fuzzy_sleep_quality(Hours, Quality, C2),
    (Quality = poor; Quality = very_poor),
    Confidence is (C1 + C2) / 2,
    Confidence >= 0.5,
    Evidence = [poor_sleep_quality(C1), inadequate_sleep_hours(Hours, C2)].

% Chronic Stress Response: prolonged stress activation
intermediate_state(User, chronic_stress_response, Confidence, Evidence) :-
    get_symptom_confidence(User, stress_level, C1),
    get_symptom_confidence(User, tension, C2),
    get_symptom_confidence(User, overwhelm, C3),
    C1 >= 0.6,
    Confidence is (C1 + C2 + C3) / 3,
    Confidence >= 0.6,
    Evidence = [high_stress(C1), tension(C2), overwhelm(C3)].

% Motivational Deficit: reduced drive and initiative
intermediate_state(User, motivational_deficit, Confidence, Evidence) :-
    get_symptom_confidence(User, motivation, C1),
    get_symptom_confidence(User, energy_level, C2),
    get_symptom_confidence(User, initiative, C3),
    C1 =< 0.4,
    Confidence is (1.0 - C1 + 1.0 - C2 + 1.0 - C3) / 3,
    Confidence >= 0.5,
    Evidence = [low_motivation(C1), low_energy(C2), low_initiative(C3)].

% Physical Neglect: reduced self-care and health behaviors
intermediate_state(User, physical_neglect, Confidence, Evidence) :-
    get_symptom_confidence(User, exercise_frequency, C1),
    get_symptom_confidence(User, self_care, C2),
    get_symptom_confidence(User, hygiene_maintenance, C3),
    C1 =< 0.3,
    Confidence is (1.0 - C1 + 1.0 - C2 + 1.0 - C3) / 3,
    Confidence >= 0.5,
    Evidence = [low_exercise(C1), poor_self_care(C2), hygiene_issues(C3)].

% Rumination: repetitive negative thinking patterns
intermediate_state(User, rumination, Confidence, Evidence) :-
    get_symptom_confidence(User, negative_thoughts, C1),
    get_symptom_confidence(User, worry_frequency, C2),
    get_symptom_confidence(User, thought_loops, C3),
    C1 >= 0.6,
    Confidence is (C1 + C2 + C3) / 3,
    Confidence >= 0.55,
    Evidence = [negative_thoughts(C1), excessive_worry(C2), thought_loops(C3)].

/*******************************************************************************
 * LAYER 3: MENTAL HEALTH CONDITION INFERENCE
 *
 * Evidence-based rules for identifying mental health conditions based on
 * intermediate psychological states and symptom patterns. Confidence scores
 * are calculated using weighted evidence aggregation.
 ******************************************************************************/

% Major Depressive Disorder: persistent depressed mood and loss of interest
mental_state(User, depression, Confidence, Evidence) :-
    intermediate_state(User, anhedonia, C1, E1),
    intermediate_state(User, motivational_deficit, C2, E2),
    (intermediate_state(User, sleep_disturbance, C3, E3) -> true ; C3 = 0.0, E3 = []),
    (intermediate_state(User, social_withdrawal, C4, E4) -> true ; C4 = 0.0, E4 = []),
    (intermediate_state(User, cognitive_impairment, C5, E5) -> true ; C5 = 0.0, E5 = []),

    % Core symptoms must be present
    C1 >= 0.5, C2 >= 0.5,

    % Weighted confidence calculation
    TotalConfidence is (C1 * 0.3 + C2 * 0.3 + C3 * 0.15 + C4 * 0.15 + C5 * 0.1),
    TotalConfidence >= 0.5,
    Confidence is TotalConfidence,

    flatten([E1, E2, E3, E4, E5], Evidence),

    % Record inference for explanation
    assertz(inference_trace(User, depression, Evidence, Confidence)).

% Generalized Anxiety Disorder: excessive worry and tension
mental_state(User, anxiety, Confidence, Evidence) :-
    intermediate_state(User, chronic_stress_response, C1, E1),
    intermediate_state(User, rumination, C2, E2),
    (get_symptom_confidence(User, panic_symptoms, C3) -> true ; C3 = 0.0),
    (intermediate_state(User, cognitive_impairment, C4, E4) -> true ; C4 = 0.0, E4 = []),
    (intermediate_state(User, sleep_disturbance, C5, E5) -> true ; C5 = 0.0, E5 = []),

    C1 >= 0.6,

    TotalConfidence is (C1 * 0.35 + C2 * 0.25 + C3 * 0.2 + C4 * 0.1 + C5 * 0.1),
    TotalConfidence >= 0.55,
    Confidence is TotalConfidence,

    E3 = [panic_symptoms(C3)],
    flatten([E1, E2, E3, E4, E5], Evidence),

    assertz(inference_trace(User, anxiety, Evidence, Confidence)).

% Burnout Syndrome: work-related chronic stress and exhaustion
mental_state(User, burnout, Confidence, Evidence) :-
    intermediate_state(User, chronic_stress_response, C1, E1),
    intermediate_state(User, motivational_deficit, C2, E2),
    get_symptom_confidence(User, work_interest, C3),
    (intermediate_state(User, emotional_dysregulation, C4, E4) -> true ; C4 = 0.0, E4 = []),
    (intermediate_state(User, physical_neglect, C5, E5) -> true ; C5 = 0.0, E5 = []),

    C1 >= 0.6, C3 =< 0.3,

    TotalConfidence is (C1 * 0.3 + C2 * 0.25 + (1.0 - C3) * 0.25 + C4 * 0.1 + C5 * 0.1),
    TotalConfidence >= 0.55,
    Confidence is TotalConfidence,

    E3 = [extremely_low_work_interest(C3)],
    flatten([E1, E2, E3, E4, E5], Evidence),

    assertz(inference_trace(User, burnout, Evidence, Confidence)).

% Mixed Anxiety-Depression: co-occurring symptoms
mental_state(User, mixed_anxiety_depression, Confidence, Evidence) :-
    mental_state(User, anxiety, C1, E1),
    mental_state(User, depression, C2, E2),
    C1 >= 0.5, C2 >= 0.5,
    Confidence is (C1 + C2) / 2,
    Evidence = [anxiety_present(C1, E1), depression_present(C2, E2)],
    assertz(inference_trace(User, mixed_anxiety_depression, Evidence, Confidence)).

% Adjustment Disorder: difficulty coping with stressors
mental_state(User, adjustment_disorder, Confidence, Evidence) :-
    get_symptom_confidence(User, coping_difficulty, C1),
    intermediate_state(User, chronic_stress_response, C2, E2),
    (intermediate_state(User, emotional_dysregulation, C3, E3) -> true ; C3 = 0.0, E3 = []),

    C1 >= 0.7, C2 >= 0.5,

    % Not meeting full criteria for depression or anxiety
    \+ (mental_state(User, depression, CD, _), CD >= 0.6),
    \+ (mental_state(User, anxiety, CA, _), CA >= 0.65),

    Confidence is (C1 * 0.4 + C2 * 0.4 + C3 * 0.2),
    Confidence >= 0.55,

    E1 = [severe_coping_difficulty(C1)],
    flatten([E1, E2, E3], Evidence),

    assertz(inference_trace(User, adjustment_disorder, Evidence, Confidence)).

% Healthy Mental State: good psychological functioning
mental_state(User, healthy, Confidence, Evidence) :-
    % No severe depression
    \+ (mental_state(User, depression, CD, _), CD >= 0.5),
    % No severe anxiety
    \+ (mental_state(User, anxiety, CA, _), CA >= 0.5),
    % No severe burnout
    \+ (mental_state(User, burnout, CB, _), CB >= 0.5),

    get_symptom_confidence(User, stress_level, Stress),
    get_symptom_confidence(User, mood_swings, Mood),
    get_symptom_confidence(User, social_interaction, Social),

    Stress =< 0.5, Mood =< 0.4, Social >= 0.6,

    Confidence is (1.0 - Stress + 1.0 - Mood + Social) / 3,
    Evidence = [low_stress(Stress), stable_mood(Mood), good_social(Social)],

    assertz(inference_trace(User, healthy, Evidence, Confidence)).

/*******************************************************************************
 * LAYER 4: PERSONALIZED INTERVENTION RECOMMENDATIONS
 *
 * Evidence-based recommendations tailored to specific mental health conditions
 * and symptom profiles. Recommendations are prioritized by urgency and impact.
 *
 * IMPORTANT: All recommendation/4 clauses must be together (no separation)
 ******************************************************************************/

% Depression intervention strategies
recommendation(User, depression, Urgency, Interventions) :-
    mental_state(User, depression, Confidence, _),
    Confidence >= 0.5,

    % Determine urgency level
    (   Confidence >= 0.8
    ->  Urgency = high
    ;   Confidence >= 0.6
    ->  Urgency = moderate
    ;   Urgency = mild
    ),

    % Core interventions
    CoreInterventions = [
        'Consult with a mental health professional (psychologist or psychiatrist)',
        'Consider evidence-based therapies: Cognitive Behavioral Therapy (CBT) or Interpersonal Therapy (IPT)',
        'Establish a daily routine with consistent sleep-wake times',
        'Engage in behavioral activation: schedule pleasant activities daily'
    ],

    % Symptom-specific additions
    findall(Intervention, depression_specific_intervention(User, Intervention), SpecificInterventions),
    append(CoreInterventions, SpecificInterventions, AllInterventions),

    % Add crisis support if severe
    (   Confidence >= 0.8
    ->  Interventions = ['URGENT: If experiencing suicidal thoughts, contact crisis helpline immediately' | AllInterventions]
    ;   Interventions = AllInterventions
    ).

% Anxiety intervention strategies
recommendation(User, anxiety, Urgency, Interventions) :-
    mental_state(User, anxiety, Confidence, _),
    Confidence >= 0.5,

    % Determine urgency level based on confidence
    (   Confidence >= 0.8
    ->  Urgency = high
    ;   Confidence >= 0.6
    ->  Urgency = moderate
    ;   Urgency = mild
    ),

    % Core interventions for anxiety
    CoreInterventions = [
        'Consult with a mental health professional for anxiety assessment',
        'Learn and practice evidence-based anxiety management: CBT, exposure therapy, or mindfulness-based stress reduction',
        'Practice diaphragmatic breathing exercises (4-7-8 technique) when anxious',
        'Limit caffeine and alcohol intake; maintain balanced nutrition'
    ],

    % Collect user-specific interventions
    findall(Intervention, anxiety_specific_intervention(User, Intervention), SpecificInterventions),

    % Combine core and specific interventions
    append(CoreInterventions, SpecificInterventions, Interventions).

% Burnout intervention strategies
recommendation(User, burnout, Urgency, Interventions) :-
    mental_state(User, burnout, Confidence, _),
    Confidence >= 0.5,

    (   Confidence >= 0.8
    ->  Urgency = high
    ;   Confidence >= 0.6
    ->  Urgency = moderate
    ;   Urgency = mild
    ),

    Interventions = [
        'Seek professional support to address burnout and prevent deterioration',
        'Evaluate work-life balance: set clear boundaries between work and personal time',
        'Take regular breaks during work; consider using vacation time',
        'Identify and communicate with supervisor about workload concerns',
        'Reconnect with the meaningful aspects of your work; rediscover purpose',
        'Prioritize self-care activities: exercise, hobbies, social connections',
        'Consider whether job modification or career transition might be necessary'
    ].

% General wellness recommendations
recommendation(User, healthy, Urgency, Interventions) :-
    mental_state(User, healthy, Confidence, _),
    Confidence >= 0.7,

    Urgency = maintenance,

    Interventions = [
        'Maintain current positive mental health habits',
        'Continue regular exercise, social connections, and stress management',
        'Practice preventive self-care: adequate sleep, balanced nutrition, mindfulness',
        'Stay connected with supportive relationships',
        'Monitor for any changes in mood or stress levels',
        'Consider periodic mental health check-ins or wellness assessments'
    ].

% Helper predicates for specific interventions (grouped together AFTER all recommendation/4)

% Depression-specific interventions
depression_specific_intervention(User, 'Increase physical activity: aim for 30 minutes of exercise 3-5 times per week') :-
    intermediate_state(User, physical_neglect, C, _), C >= 0.5.

depression_specific_intervention(User, 'Practice sleep hygiene: maintain consistent bedtime, avoid screens before sleep') :-
    intermediate_state(User, sleep_disturbance, C, _), C >= 0.5.

depression_specific_intervention(User, 'Reconnect with supportive friends or family members; consider joining a support group') :-
    intermediate_state(User, social_withdrawal, C, _), C >= 0.6.

depression_specific_intervention(User, 'Break tasks into small, manageable steps; celebrate small accomplishments') :-
    intermediate_state(User, motivational_deficit, C, _), C >= 0.6.

% Anxiety-specific interventions
anxiety_specific_intervention(User, 'Practice progressive muscle relaxation daily to reduce physical tension') :-
    get_symptom_confidence(User, tension, C), C >= 0.6.

anxiety_specific_intervention(User, 'Schedule "worry time": allocate 15 minutes daily to address concerns, then practice letting go') :-
    intermediate_state(User, rumination, C, _), C >= 0.6.

anxiety_specific_intervention(User, 'Improve sleep quality through relaxation routines and sleep-conducive environment') :-
    intermediate_state(User, sleep_disturbance, C, _), C >= 0.5.

anxiety_specific_intervention(User, 'Try grounding techniques (5-4-3-2-1 sensory exercise) during panic symptoms') :-
    get_symptom_confidence(User, panic_symptoms, C), C >= 0.6.

/*******************************************************************************
 * EXPLANATION GENERATION ENGINE
 *
 * Generates human-readable explanations of the reasoning process, showing
 * the evidence chain from symptoms to conclusions. Critical for transparency
 * and building trust in AI recommendations.
 ******************************************************************************/

% Generate full explanation trace
explain_reasoning(User, Condition) :-
    format('~n=== REASONING EXPLANATION FOR ~w ===~n', [User]),
    format('Target Condition: ~w~n~n', [Condition]),

    (mental_state(User, Condition, Confidence, Evidence) ->
        format('CONCLUSION: ~w detected with confidence: ~2f%~n~n',
               [Condition, Confidence * 100]),
        format('EVIDENCE CHAIN:~n'),
        explain_evidence(Evidence, 1),
        format('~nRECOMMENDATIONS:~n'),
        (recommendation(User, Condition, Urgency, Recs) ->
            format('Urgency Level: ~w~n~n', [Urgency]),
            print_recommendations(Recs, 1)
        ; format('No specific recommendations available.~n'))
    ;
        format('Condition ~w was not inferred for user ~w~n', [Condition, User])
    ).

% Recursively explain evidence items
explain_evidence([], _).
explain_evidence([Evidence|Rest], N) :-
    Evidence =.. [Symptom, Value],
    format('  ~w. ~w = ~2f~n', [N, Symptom, Value]),
    N1 is N + 1,
    explain_evidence(Rest, N1).
explain_evidence([Evidence|Rest], N) :-
    Evidence =.. [Symptom, Value, SubEvidence],
    format('  ~w. ~w = ~2f~n', [N, Symptom, Value]),
    format('     Supporting: ~w~n', [SubEvidence]),
    N1 is N + 1,
    explain_evidence(Rest, N1).
explain_evidence([_|Rest], N) :-
    N1 is N + 1,
    explain_evidence(Rest, N1).

% Print recommendations with numbering
print_recommendations([], _).
print_recommendations([Rec|Rest], N) :-
    format('  ~w. ~w~n', [N, Rec]),
    N1 is N + 1,
    print_recommendations(Rest, N1).

% Generate complete mental health report
generate_report(User) :-
    format('~n============================================================~n'),
    format('      MINDLOGIC COGNITIVE REASONING REPORT                  ~n'),
    format('============================================================~n~n'),
    format('User: ~w~n', [User]),
    format('Analysis Date: ~w~n~n', ['2025-11-08']),

    format('------------------------------------------------------------~n'),
    format('SYMPTOM PROFILE~n'),
    format('------------------------------------------------------------~n'),
    findall(symptom(S, V), user_symptom(User, S, V), Symptoms),
    print_symptoms(Symptoms),

    format('~n------------------------------------------------------------~n'),
    format('INTERMEDIATE PSYCHOLOGICAL STATES~n'),
    format('------------------------------------------------------------~n'),
    findall(state(State, Conf),
            intermediate_state(User, State, Conf, _),
            States),
    (States = [] ->
        format('No significant intermediate states identified.~n')
    ; print_states(States)),

    format('~n------------------------------------------------------------~n'),
    format('MENTAL HEALTH ASSESSMENT~n'),
    format('------------------------------------------------------------~n'),
    findall(condition(Cond, Conf),
            mental_state(User, Cond, Conf, _),
            Conditions),
    (Conditions = [] ->
        format('No mental health conditions identified.~n')
    ; print_conditions(Conditions)),

    format('~n------------------------------------------------------------~n'),
    format('PERSONALIZED RECOMMENDATIONS~n'),
    format('------------------------------------------------------------~n'),
    findall(rec(Cond, Urgency, Recs),
            recommendation(User, Cond, Urgency, Recs),
            AllRecs),
    (AllRecs = [] ->
        format('No specific recommendations at this time.~n')
    ; print_all_recommendations(AllRecs)),

    format('~n============================================================~n~n').

print_symptoms([]).
print_symptoms([symptom(S, V)|Rest]) :-
    format('  * ~w: ~w~n', [S, V]),
    print_symptoms(Rest).

print_states([]).
print_states([state(State, Conf)|Rest]) :-
    format('  * ~w (confidence: ~2f%)~n', [State, Conf * 100]),
    print_states(Rest).

print_conditions([]).
print_conditions([condition(Cond, Conf)|Rest]) :-
    format('  * ~w: ~2f% confidence~n', [Cond, Conf * 100]),
    print_conditions(Rest).

print_all_recommendations([]).
print_all_recommendations([rec(Cond, Urgency, Recs)|Rest]) :-
    format('~nFor ~w (Urgency: ~w):~n', [Cond, Urgency]),
    print_recommendations(Recs, 1),
    print_all_recommendations(Rest).

/*******************************************************************************
 * UTILITY PREDICATES AND HELPER FUNCTIONS
 ******************************************************************************/

% Get symptom confidence with default handling
get_symptom_confidence(User, Symptom, Confidence) :-
    user_symptom(User, Symptom, Value),
    (number(Value) ->
        Confidence = Value
    ;
        fuzzy_value(Value, Confidence)
    ), !.
get_symptom_confidence(_, _, 0.0).

% Clear all user data (for testing/reset)
clear_user_data(User) :-
    retractall(user_symptom(User, _, _)),
    retractall(inference_trace(User, _, _, _)),
    retractall(explanation_path(User, _, _)).

% List all detected conditions for a user
list_conditions(User) :-
    format('~nDetected conditions for ~w:~n', [User]),
    findall(Cond-Conf, mental_state(User, Cond, Conf, _), Conditions),
    (Conditions = [] ->
        format('  No conditions detected.~n')
    ; print_condition_list(Conditions)).

print_condition_list([]).
print_condition_list([Cond-Conf|Rest]) :-
    format('  * ~w: ~2f%~n', [Cond, Conf * 100]),
    print_condition_list(Rest).

/*******************************************************************************
 * SAMPLE INTERACTION: DEMONSTRATION WITH REALISTIC USER DATA
 ******************************************************************************/

% Sample User 1: Moderate Depression Case
load_sample_user1 :-
    clear_user_data(alice),

    % Stress and emotional symptoms
    assertz(user_symptom(alice, stress_level, high)),
    assertz(user_symptom(alice, mood_swings, moderate)),
    assertz(user_symptom(alice, irritability, mild)),

    % Sleep and energy
    assertz(user_symptom(alice, sleep_quality, poor)),
    assertz(user_symptom(alice, sleep_hours, 5)),
    assertz(user_symptom(alice, energy_level, low)),

    % Motivation and interest
    assertz(user_symptom(alice, motivation, minimal)),
    assertz(user_symptom(alice, work_interest, low)),
    assertz(user_symptom(alice, hobby_engagement, minimal)),
    assertz(user_symptom(alice, pleasure_from_activities, low)),

    % Social and cognitive
    assertz(user_symptom(alice, social_interaction, low)),
    assertz(user_symptom(alice, isolation_preference, moderate)),
    assertz(user_symptom(alice, concentration_difficulty, moderate)),
    assertz(user_symptom(alice, memory_problems, mild)),

    % Coping and lifestyle
    assertz(user_symptom(alice, coping_difficulty, moderate)),
    assertz(user_symptom(alice, exercise_frequency, 0.1)),
    assertz(user_symptom(alice, self_care, poor)),

    % Thought patterns
    assertz(user_symptom(alice, negative_thoughts, high)),
    assertz(user_symptom(alice, worry_frequency, moderate)),

    format('Sample User 1 (Alice - Depression Profile) loaded.~n').

% Sample User 2: Severe Anxiety Case
load_sample_user2 :-
    clear_user_data(bob),

    assertz(user_symptom(bob, stress_level, extreme)),
    assertz(user_symptom(bob, tension, severe)),
    assertz(user_symptom(bob, overwhelm, high)),
    assertz(user_symptom(bob, panic_symptoms, high)),
    assertz(user_symptom(bob, worry_frequency, extreme)),
    assertz(user_symptom(bob, negative_thoughts, severe)),
    assertz(user_symptom(bob, thought_loops, high)),
    assertz(user_symptom(bob, sleep_quality, very_poor)),
    assertz(user_symptom(bob, sleep_hours, 4)),
    assertz(user_symptom(bob, concentration_difficulty, severe)),
    assertz(user_symptom(bob, decision_making_difficulty, high)),
    assertz(user_symptom(bob, irritability, high)),
    assertz(user_symptom(bob, social_interaction, moderate)),
    assertz(user_symptom(bob, work_interest, moderate)),
    assertz(user_symptom(bob, motivation, moderate)),

    format('Sample User 2 (Bob - Anxiety Profile) loaded.~n').

% Sample User 3: Burnout Case
load_sample_user3 :-
    clear_user_data(carol),

    assertz(user_symptom(carol, stress_level, extreme)),
    assertz(user_symptom(carol, tension, severe)),
    assertz(user_symptom(carol, overwhelm, extreme)),
    assertz(user_symptom(carol, work_interest, minimal)),
    assertz(user_symptom(carol, motivation, low)),
    assertz(user_symptom(carol, energy_level, minimal)),
    assertz(user_symptom(carol, emotional_outbursts, moderate)),
    assertz(user_symptom(carol, irritability, high)),
    assertz(user_symptom(carol, mood_swings, moderate)),
    assertz(user_symptom(carol, sleep_quality, poor)),
    assertz(user_symptom(carol, sleep_hours, 5.5)),
    assertz(user_symptom(carol, exercise_frequency, 0.0)),
    assertz(user_symptom(carol, self_care, poor)),
    assertz(user_symptom(carol, coping_difficulty, extreme)),
    assertz(user_symptom(carol, social_interaction, low)),

    format('Sample User 3 (Carol - Burnout Profile) loaded.~n').

% Sample User 4: Healthy Baseline
load_sample_user4 :-
    clear_user_data(dave),

    assertz(user_symptom(dave, stress_level, mild)),
    assertz(user_symptom(dave, mood_swings, minimal)),
    assertz(user_symptom(dave, sleep_quality, good)),
    assertz(user_symptom(dave, sleep_hours, 7.5)),
    assertz(user_symptom(dave, energy_level, high)),
    assertz(user_symptom(dave, motivation, high)),
    assertz(user_symptom(dave, work_interest, high)),
    assertz(user_symptom(dave, social_interaction, high)),
    assertz(user_symptom(dave, exercise_frequency, 0.8)),
    assertz(user_symptom(dave, coping_difficulty, minimal)),
    assertz(user_symptom(dave, concentration_difficulty, minimal)),

    format('Sample User 4 (Dave - Healthy Profile) loaded.~n').

/*******************************************************************************
 * MANUAL USER INPUT INTERFACE
 *
 * Interactive system for collecting user symptoms through guided questions
 ******************************************************************************/

% Main interactive assessment entry point
start_assessment :-
    clear_screen,
    print_header,
    format('~nWelcome to MindLogic Mental Health Assessment~n'),
    format('This interactive system will ask you questions about your mental health.~n'),
    format('Your responses will be analyzed to provide personalized insights.~n~n'),
    format('Please enter your name or ID: '),
    read_line_to_string(user_input, UserID),
    format('~nThank you, ~w. Let us begin the assessment.~n~n', [UserID]),
    collect_user_symptoms(UserID),
    format('~n~nAssessment complete! Generating your personalized report...~n~n'),
    sleep(1),
    generate_report(UserID),
    format('~nWould you like a detailed explanation? (yes/no): '),
    read_line_to_string(user_input, Response),
    (downcase_atom(Response, yes) ->
        ask_condition_explanation(UserID)
    ; format('~nThank you for using MindLogic. Take care!~n')).

% Collect all symptoms through interactive questions
collect_user_symptoms(UserID) :-
    clear_user_data(UserID),

    % Stress and Emotional Symptoms
    format('~n------------------------------------------------------------~n'),
    format('Section 1: Stress and Emotional Well-being~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, stress_level,
        'How would you rate your current stress level?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe', 'extreme']),
    ask_symptom(UserID, mood_swings,
        'How often do you experience mood swings?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, irritability,
        'How irritable have you been feeling?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, tension,
        'How much physical tension do you experience?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, overwhelm,
        'How often do you feel overwhelmed?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),

    % Sleep Quality
    format('~n------------------------------------------------------------~n'),
    format('Section 2: Sleep Patterns~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, sleep_quality,
        'How would you rate your sleep quality?',
        ['very_poor', 'poor', 'fair', 'good', 'excellent']),
    ask_numeric_symptom(UserID, sleep_hours,
        'On average, how many hours do you sleep per night? (0-12)'),

    % Motivation and Energy
    format('~n------------------------------------------------------------~n'),
    format('Section 3: Motivation and Energy~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, motivation,
        'How would you rate your current motivation level?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),
    ask_symptom(UserID, energy_level,
        'How would you rate your energy level?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),
    ask_symptom(UserID, work_interest,
        'How interested are you in your work/daily activities?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),
    ask_symptom(UserID, hobby_engagement,
        'How engaged are you with hobbies or leisure activities?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),
    ask_symptom(UserID, pleasure_from_activities,
        'How much pleasure do you get from activities you used to enjoy?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),

    % Social Functioning
    format('~n------------------------------------------------------------~n'),
    format('Section 4: Social Interaction~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, social_interaction,
        'How would you rate your level of social interaction?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),
    ask_symptom(UserID, isolation_preference,
        'How much do you prefer being alone/isolated?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),
    ask_symptom(UserID, communication_avoidance,
        'How often do you avoid communication with others?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']),

    % Cognitive Symptoms
    format('~n------------------------------------------------------------~n'),
    format('Section 5: Thinking and Concentration~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, concentration_difficulty,
        'How difficult is it to concentrate?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, memory_problems,
        'How much difficulty do you have with memory?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, decision_making_difficulty,
        'How difficult is making decisions?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, negative_thoughts,
        'How often do you have negative thoughts?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe', 'extreme']),
    ask_symptom(UserID, worry_frequency,
        'How often do you worry?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe', 'extreme']),
    ask_symptom(UserID, thought_loops,
        'Do you get stuck in repetitive thinking patterns?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),

    % Anxiety Symptoms
    format('~n------------------------------------------------------------~n'),
    format('Section 6: Anxiety and Panic~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, panic_symptoms,
        'How often do you experience panic or anxiety attacks?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),

    % Coping and Lifestyle
    format('~n------------------------------------------------------------~n'),
    format('Section 7: Coping and Self-Care~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, coping_difficulty,
        'How difficult is it to cope with daily stressors?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe', 'extreme']),
    ask_numeric_symptom(UserID, exercise_frequency,
        'How many times per week do you exercise? (0-7)'),
    ask_symptom(UserID, self_care,
        'How would you rate your self-care habits?',
        ['very_poor', 'poor', 'fair', 'good', 'excellent']),
    ask_symptom(UserID, hygiene_maintenance,
        'How well are you maintaining personal hygiene?',
        ['very_poor', 'poor', 'fair', 'good', 'excellent']),

    % Additional Context
    format('~n------------------------------------------------------------~n'),
    format('Section 8: Additional Information~n'),
    format('------------------------------------------------------------~n'),
    ask_symptom(UserID, emotional_outbursts,
        'How often do you have emotional outbursts?',
        ['none', 'minimal', 'mild', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, initiative,
        'How much initiative do you take in daily tasks?',
        ['none', 'minimal', 'low', 'moderate', 'high', 'very_high']).

% Ask a symptom question with predefined options
ask_symptom(UserID, Symptom, Question, Options) :-
    format('~n~w~n', [Question]),
    print_options(Options, 1),
    length(Options, MaxChoice),
    format('Enter your choice (1-~w): ', [MaxChoice]),
    read_line_to_string(user_input, Input),
    (atom_string(InputAtom, Input), atom_number(InputAtom, Choice),
     Choice >= 1, Choice =< MaxChoice ->
        nth1(Choice, Options, SelectedOption),
        assertz(user_symptom(UserID, Symptom, SelectedOption)),
        format('  + Recorded: ~w~n', [SelectedOption])
    ;
        format('  Invalid input. Please try again.~n'),
        ask_symptom(UserID, Symptom, Question, Options)
    ).

% Ask a numeric symptom question
ask_numeric_symptom(UserID, Symptom, Question) :-
    format('~n~w~n', [Question]),
    format('Enter a number: '),
    read_line_to_string(user_input, Input),
    (atom_string(InputAtom, Input), atom_number(InputAtom, Value),
     number(Value), Value >= 0 ->
        assertz(user_symptom(UserID, Symptom, Value)),
        format('  + Recorded: ~w~n', [Value])
    ;
        format('  Invalid input. Please enter a valid number.~n'),
        ask_numeric_symptom(UserID, Symptom, Question)
    ).

% Print option list
print_options([], _).
print_options([Option|Rest], N) :-
    format('  ~w. ~w~n', [N, Option]),
    N1 is N + 1,
    print_options(Rest, N1).

% Ask which condition to explain
ask_condition_explanation(UserID) :-
    findall(Cond, mental_state(UserID, Cond, _, _), Conditions),
    (Conditions = [] ->
        format('~nNo conditions were detected to explain.~n')
    ;
        format('~nWhich condition would you like explained?~n'),
        print_options(Conditions, 1),
        length(Conditions, MaxChoice),
        format('Enter choice: '),
        read_line_to_string(user_input, Input),
        (atom_string(InputAtom, Input), atom_number(InputAtom, Choice),
         Choice >= 1, Choice =< MaxChoice ->
            nth1(Choice, Conditions, SelectedCondition),
            explain_reasoning(UserID, SelectedCondition)
        ;
            format('Invalid choice.~n')
        )
    ).

% Simple clear screen (works on most terminals)
clear_screen :-
    format('~c[2J', [27]).

% Print header
print_header :-
    format('~n'),
    format('============================================================~n'),
    format('           MINDLOGIC INTERACTIVE ASSESSMENT                 ~n'),
    format('      Cognitive Reasoning for Mental Health Support         ~n'),
    format('============================================================~n').

/*******************************************************************************
 * QUICK MANUAL INPUT - Simplified interface for faster data entry
 ******************************************************************************/

% Quick assessment with essential questions only
quick_assessment :-
    clear_screen,
    print_header,
    format('~n** Quick Assessment Mode (8 Essential Questions) **~n~n'),
    format('Please enter your name or ID: '),
    read_line_to_string(user_input, UserID),
    clear_user_data(UserID),

    % Essential questions only
    ask_symptom(UserID, stress_level,
        '1. Current stress level?',
        ['low', 'moderate', 'high', 'extreme']),
    ask_numeric_symptom(UserID, sleep_hours,
        '2. Average sleep hours per night? (0-12)'),
    ask_symptom(UserID, mood_swings,
        '3. Frequency of mood changes?',
        ['minimal', 'moderate', 'high', 'severe']),
    ask_symptom(UserID, motivation,
        '4. Current motivation level?',
        ['minimal', 'low', 'moderate', 'high']),
    ask_symptom(UserID, work_interest,
        '5. Interest in work/activities?',
        ['minimal', 'low', 'moderate', 'high']),
    ask_symptom(UserID, social_interaction,
        '6. Level of social interaction?',
        ['minimal', 'low', 'moderate', 'high']),
    ask_symptom(UserID, worry_frequency,
        '7. How often do you worry?',
        ['minimal', 'moderate', 'high', 'extreme']),
    ask_symptom(UserID, coping_difficulty,
        '8. Difficulty coping with stress?',
        ['minimal', 'moderate', 'high', 'extreme']),

    format('~n~nQuick assessment complete! Generating report...~n~n'),
    sleep(1),
    generate_report(UserID).

/*******************************************************************************
 * CUSTOM SYMPTOM INPUT - Direct manual entry for advanced users
 ******************************************************************************/

% Direct symptom entry for power users
manual_entry :-
    format('~n============================================================~n'),
    format('              MANUAL SYMPTOM ENTRY MODE                     ~n'),
    format('============================================================~n~n'),
    format('Enter user ID: '),
    read_line_to_string(user_input, UserID),
    clear_user_data(UserID),
    format('~nEnter symptoms in format: symptom_name value~n'),
    format('Example: stress_level high~n'),
    format('Type "done" when finished, "list" to see options~n~n'),
    manual_entry_loop(UserID).

manual_entry_loop(UserID) :-
    format('> '),
    read_line_to_string(user_input, Input),
    downcase_atom(Input, InputLower),
    (InputLower = 'done' ->
        format('~nGenerating report...~n~n'),
        generate_report(UserID)
    ; InputLower = 'list' ->
        show_symptom_list,
        manual_entry_loop(UserID)
    ; InputLower = 'help' ->
        show_manual_entry_help,
        manual_entry_loop(UserID)
    ;
        parse_manual_input(UserID, Input),
        manual_entry_loop(UserID)
    ).

% Parse "symptom value" input
parse_manual_input(UserID, Input) :-
    split_string(Input, " ", " ", [SymptomStr, ValueStr]),
    atom_string(Symptom, SymptomStr),
    atom_string(ValueAtom, ValueStr),
    (atom_number(ValueAtom, Value) ->
        assertz(user_symptom(UserID, Symptom, Value)),
        format('  + Added: ~w = ~w~n', [Symptom, Value])
    ;
        assertz(user_symptom(UserID, Symptom, ValueAtom)),
        format('  + Added: ~w = ~w~n', [Symptom, ValueAtom])
    ), !.
parse_manual_input(_, _) :-
    format('  x Invalid format. Use: symptom_name value~n').

% Show available symptoms
show_symptom_list :-
    format('~nAvailable symptoms:~n'),
    format('  Emotional: stress_level, mood_swings, irritability, tension~n'),
    format('  Sleep: sleep_quality, sleep_hours~n'),
    format('  Motivation: motivation, energy_level, work_interest~n'),
    format('  Social: social_interaction, isolation_preference~n'),
    format('  Cognitive: concentration_difficulty, memory_problems, negative_thoughts~n'),
    format('  Anxiety: panic_symptoms, worry_frequency, thought_loops~n'),
    format('  Coping: coping_difficulty, exercise_frequency, self_care~n~n'),
    format('Values: none, minimal, low, mild, moderate, high, severe, extreme~n'),
    format('Or numeric: 0.0-1.0 or actual numbers (e.g., sleep_hours 7)~n~n').

show_manual_entry_help :-
    format('~nMANUAL ENTRY HELP:~n'),
    format('  Format: symptom_name value~n'),
    format('  Example: stress_level high~n'),
    format('  Example: sleep_hours 6~n'),
    format('  Commands:~n'),
    format('    - "list" : Show available symptoms~n'),
    format('    - "help" : Show this help~n'),
    format('    - "done" : Finish and generate report~n~n').

/*******************************************************************************
 * INTERACTIVE DEMONSTRATION
 *
 * Run these queries to see the system in action:
 *
 * MANUAL INPUT:
 * ?- start_assessment.          % Full guided assessment
 * ?- quick_assessment.          % Quick 8-question assessment
 * ?- manual_entry.              % Direct symptom entry
 *
 * SAMPLE DEMOS:
 * ?- load_sample_user1, generate_report(alice).
 * ?- explain_reasoning(alice, depression).
 * ?- load_sample_user2, generate_report(bob).
 * ?- explain_reasoning(bob, anxiety).
 * ?- load_sample_user3, generate_report(carol).
 * ?- list_conditions(alice).
 * ?- demo_all.                  % Run all sample users
 ******************************************************************************/

demo_all :-
    format('~n============================================================~n'),
    format('       MINDLOGIC DEMONSTRATION: ALL SAMPLE USERS            ~n'),
    format('============================================================~n'),

    load_sample_user1,
    generate_report(alice),

    load_sample_user2,
    generate_report(bob),

    load_sample_user3,
    generate_report(carol),

    load_sample_user4,
    generate_report(dave),

    format('~n============================================================~n'),
    format('Demonstration complete. Try these queries:~n'),
    format('  * explain_reasoning(alice, depression).~n'),
    format('  * explain_reasoning(bob, anxiety).~n'),
    format('  * list_conditions(carol).~n'),
    format('============================================================~n~n').

/*******************************************************************************
 * BATCH PROCESSING FOR CSV DATA INTEGRATION
 *
 * Predicates for loading multiple users from structured data formats
 ******************************************************************************/

% Load user from list of symptom-value pairs
load_user_data(User, SymptomList) :-
    clear_user_data(User),
    load_symptoms(User, SymptomList),
    length(SymptomList, Count),
    format('User ~w loaded with ~w symptoms.~n', [User, Count]).

load_symptoms(_, []).
load_symptoms(User, [Symptom-Value|Rest]) :-
    assertz(user_symptom(User, Symptom, Value)),
    load_symptoms(User, Rest).

% Batch analyze multiple users and generate summary
batch_analyze(UserList) :-
    format('~n============================================================~n'),
    format('              BATCH ANALYSIS SUMMARY                        ~n'),
    format('============================================================~n~n'),
    batch_analyze_users(UserList).

batch_analyze_users([]).
batch_analyze_users([User|Rest]) :-
    format('~n--- User: ~w ---~n', [User]),
    findall(Cond-Conf, mental_state(User, Cond, Conf, _), Conditions),
    (Conditions = [] ->
        format('  Status: No conditions detected (likely healthy)~n')
    ;
        format('  Detected conditions:~n'),
        print_condition_list(Conditions)
    ),
    batch_analyze_users(Rest).

/*******************************************************************************
 * CONFIDENCE CALIBRATION AND THRESHOLD TUNING
 *
 * Utilities for adjusting sensitivity of the reasoning system
 ******************************************************************************/

% Suggest condition based on relaxed thresholds (for screening)
screening_mode(User, Condition, Confidence) :-
    mental_state(User, Condition, Conf, _),
    Conf >= 0.3,  % Lower threshold for screening
    Confidence = Conf.

% Strict diagnostic mode (higher confidence required)
diagnostic_mode(User, Condition, Confidence) :-
    mental_state(User, Condition, Conf, _),
    Conf >= 0.7,  % Higher threshold for diagnosis
    Confidence = Conf.

% Risk assessment: identify users needing immediate attention
high_risk_assessment(User) :-
    format('~nHIGH RISK ASSESSMENT for ~w:~n', [User]),
    (   (mental_state(User, depression, C1, _), C1 >= 0.8)
    ->  format('  ! ALERT: Severe depression detected (~2f%)~n', [C1 * 100])
    ;   true
    ),
    (   (mental_state(User, anxiety, C2, _), C2 >= 0.8)
    ->  format('  ! ALERT: Severe anxiety detected (~2f%)~n', [C2 * 100])
    ;   true
    ),
    (   (mental_state(User, burnout, C3, _), C3 >= 0.8)
    ->  format('  ! WARNING: Critical burnout level (~2f%)~n', [C3 * 100])
    ;   true
    ),
    (   (mental_state(User, depression, CD, _), CD >= 0.8)
    ;   (mental_state(User, anxiety, CA, _), CA >= 0.8)
    ;   (mental_state(User, burnout, CB, _), CB >= 0.8)
    ) ->
        format('  -> RECOMMENDATION: Immediate professional intervention required~n')
    ;
        format('  No high-risk conditions detected.~n')
    ).

/*******************************************************************************
 * VALIDATION AND TESTING FRAMEWORK
 ******************************************************************************/

% Test case structure: test_case(Name, User, ExpectedConditions)
run_test_suite :-
    format('~n============================================================~n'),
    format('              MINDLOGIC TEST SUITE                          ~n'),
    format('============================================================~n~n'),

    test_depression_detection,
    test_anxiety_detection,
    test_burnout_detection,
    test_healthy_state,

    format('~n============================================================~n'),
    format('All tests completed.~n'),
    format('============================================================~n~n').

test_depression_detection :-
    format('TEST: Depression Detection~n'),
    load_sample_user1,
    (mental_state(alice, depression, Conf, _) ->
        format('  + PASS: Depression detected with confidence ~2f%~n', [Conf * 100])
    ;
        format('  x FAIL: Depression not detected~n')
    ).

test_anxiety_detection :-
    format('TEST: Anxiety Detection~n'),
    load_sample_user2,
    (mental_state(bob, anxiety, Conf, _) ->
        format('  + PASS: Anxiety detected with confidence ~2f%~n', [Conf * 100])
    ;
        format('  x FAIL: Anxiety not detected~n')
    ).

test_burnout_detection :-
    format('TEST: Burnout Detection~n'),
    load_sample_user3,
    (mental_state(carol, burnout, Conf, _) ->
        format('  + PASS: Burnout detected with confidence ~2f%~n', [Conf * 100])
    ;
        format('  x FAIL: Burnout not detected~n')
    ).

test_healthy_state :-
    format('TEST: Healthy State Recognition~n'),
    load_sample_user4,
    (mental_state(dave, healthy, Conf, _) ->
        format('  + PASS: Healthy state recognized with confidence ~2f%~n', [Conf * 100])
    ;
        format('  x FAIL: Healthy state not recognized~n')
    ).

/*******************************************************************************
 * END OF MINDLOGIC COGNITIVE REASONING FRAMEWORK
 *
 * Usage Summary:
 * 1. Load user data: load_sample_user1.
 * 2. Generate report: generate_report(alice).
 * 3. Get explanations: explain_reasoning(alice, depression).
 * 4. Run all demos: demo_all.
 * 5. Run tests: run_test_suite.
 *
 * For CSV integration, see Python bridge in separate file.
 ******************************************************************************/
